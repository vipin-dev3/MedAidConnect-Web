import cv2
import numpy as np
import os
import logging
import re
import difflib
from django.conf import settings
from .models import OCRResult
from hospitals.models import Doctor, Hospital

logger = logging.getLogger(__name__)

class VerificationService:
    @staticmethod
    def validate_against_db(ocr_data):
        """
        Validates extracted OCR data against PostgreSQL records.
        Returns a validation status dictionary.
        """
        doctor_name = ocr_data.get("doctor_name")
        reg_no = ocr_data.get("registration_no")
        hospital_name = ocr_data.get("hospital_name")
        department = ocr_data.get("department")

        validation = {
            "doctor_verified": False,
            "hospital_verified": False,
            "department_verified": False,
            "overall_valid": False,
            "mismatches": []
        }

        # 1. Validate Doctor & Reg No
        doctor = None
        if reg_no:
            # Robust Reg No search: Try exact, then try stripped versions
            doctor = Doctor.objects.filter(registration_number__iexact=reg_no).first()
            if not doctor:
                clean_reg = re.sub(r'[^A-Z0-9]', '', reg_no.upper())
                # This is a bit slow but ensures we find doctors even with OCR punctuation errors
                for d in Doctor.objects.all():
                    if re.sub(r'[^A-Z0-9]', '', d.registration_number.upper()) == clean_reg:
                        doctor = d
                        break
        
        if doctor:
            validation["doctor_verified"] = True
            # Normalize names for robust comparison (ignore "Dr.", titles, and case)
            def normalize_name(n):
                if not n: return ""
                n = n.lower().replace("dr.", "").replace("dr", "").replace(".", "").strip()
                return " ".join(n.split())

            clean_ocr = normalize_name(doctor_name)
            clean_db = normalize_name(doctor.doctor_name)
            
            if clean_ocr != clean_db and clean_ocr not in clean_db and clean_db not in clean_ocr:
                validation["mismatches"].append(f"Doctor name mismatch: Found {doctor_name}, Expected {doctor.doctor_name}")
        else:
            validation["mismatches"].append(f"Doctor registration {reg_no} not found in database.")

        # 2. Validate Hospital
        if hospital_name:
            hospital = Hospital.objects.filter(name__icontains=hospital_name).first()
            if hospital:
                validation["hospital_verified"] = True
                if doctor and doctor.hospital != hospital:
                     validation["mismatches"].append(f"Doctor {doctor_name} is not associated with {hospital_name}.")
            else:
                validation["mismatches"].append(f"Hospital {hospital_name} not found in database.")

        validation["overall_valid"] = validation["doctor_verified"] and validation["hospital_verified"]
        return validation

    @staticmethod
    def compare_fields(ocr_data, form_data):
        """
        Compares OCR results with user-submitted form data.
        """
        results = {
            "matched_fields": [],
            "missing_fields": [],
            "field_scores": {}
        }
        
        comparison_map = {
            "patient_name": "patient_name",
            "bill_amount": "amount_needed"
        }
        
        match_count = 0
        total_checks = len(comparison_map)
        
        for ocr_key, form_key in comparison_map.items():
            ocr_val = str(ocr_data.get(ocr_key, "")).lower().strip()
            form_val = str(form_data.get(form_key, "")).lower().strip()
            
            if not ocr_val or not form_val:
                results["missing_fields"].append(form_key)
                results["field_scores"][form_key] = 0.0
                continue

            is_match = False
            
            if ocr_key == "patient_name":
                # Use fuzzy logic for names in cross-check
                ratio = difflib.SequenceMatcher(None, ocr_val, form_val).ratio()
                if ratio > 0.75:
                    is_match = True
            elif ocr_key == "bill_amount":
                # Use proportional financial buffer for amounts
                # CHANGE: Allow documents with HIGHER amounts than requested
                try:
                    f_amt = float(form_val)
                    o_amt = float(ocr_val)
                    buffer = max(100.0, f_amt * 0.05)
                    # Match if document amount is at least (requested - buffer)
                    if o_amt >= (f_amt - buffer):
                        is_match = True
                except (ValueError, TypeError):
                    if ocr_val in form_val or form_val in ocr_val:
                        is_match = True
            else:
                # Substring match for other fields
                if ocr_val in form_val or form_val in ocr_val:
                    is_match = True
            
            if is_match:
                results["matched_fields"].append(form_key)
                results["field_scores"][form_key] = 1.0
                match_count += 1
            else:
                results["missing_fields"].append(form_key)
                results["field_scores"][form_key] = 0.0
                
        results["ocr_match_percentage"] = (match_count / total_checks) * 100 if total_checks > 0 else 0
        return results

    @staticmethod
    def verify_signature(uploaded_image_path, doctor_id):
        """
        Existing signature verification logic (Keep OpenCV).
        """
        try:
            doctor = Doctor.objects.get(id=doctor_id)
            if not doctor.signature_image:
                return {"score": 0, "status": "Rejected", "error": "No reference signature"}
            
            ref_path = doctor.signature_image.path
            
            # Load images in grayscale
            img1 = cv2.imread(ref_path, cv2.IMREAD_GRAYSCALE)
            img2 = cv2.imread(uploaded_image_path, cv2.IMREAD_GRAYSCALE)
            
            if img1 is None or img2 is None:
                return {"score": 0, "status": "Rejected", "error": "Image loading failed"}

            # ORB Feature Matching
            orb = cv2.ORB_create(nfeatures=1000)
            kp1, des1 = orb.detectAndCompute(img1, None)
            kp2, des2 = orb.detectAndCompute(img2, None)
            
            if des1 is None or des2 is None:
                return {"score": 0, "status": "Rejected", "error": "No features found"}

            bf = cv2.BFMatcher(cv2.NORM_HAMMING, crossCheck=True)
            matches = bf.match(des1, des2)
            matches = sorted(matches, key=lambda x: x.distance)
            
            good_matches = [m for m in matches if m.distance < 50]
            score = (len(good_matches) / max(len(kp1), len(kp2))) * 100
            score = min(score * 2, 100.0) 
            
            status = "Verified" if score > 40 else "Rejected"
            
            return {
                "score": round(score, 2),
                "status": status,
                "match_count": len(good_matches)
            }
        except Exception as e:
            logger.error(f"Signature Verification Error: {e}")
            return {"score": 0, "status": "Rejected", "error": str(e)}
