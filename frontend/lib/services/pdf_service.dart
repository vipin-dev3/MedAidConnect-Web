import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/donation_history_model.dart';
import '../models/user_model.dart';

class PdfService {
  static Future<void> generateAndDownloadReceipt({
    required DonationHistoryModel donation,
    UserModel? user,
  }) async {
    final pdf = pw.Document();

    final fmt = NumberFormat.currency(symbol: 'Rs.', decimalDigits: 2, locale: 'en_IN');
    final date = DateFormat('dd MMMM yyyy').format(donation.createdAt.toLocal());
    final time = DateFormat('hh:mm a').format(donation.createdAt.toLocal());

    // Load fonts for better styling if needed, or use default
    final font = await PdfGoogleFonts.poppinsRegular();
    final boldFont = await PdfGoogleFonts.poppinsBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(40),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          "MEDAID CONNECT",
                          style: pw.TextStyle(
                            font: boldFont,
                            fontSize: 24,
                            color: PdfColors.amber800,
                          ),
                        ),
                        pw.Text(
                          "Together We Save Lives",
                          style: pw.TextStyle(font: font, fontSize: 10, color: PdfColors.grey700),
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text("RECEIPT", style: pw.TextStyle(font: boldFont, fontSize: 20)),
                        pw.Text("ID: ${donation.id}", style: pw.TextStyle(font: font, fontSize: 10)),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 40),
                pw.Divider(),
                pw.SizedBox(height: 20),

                // Success Message
                pw.Center(
                  child: pw.Column(
                    children: [
                      pw.Text(
                        "Donation Successful",
                        style: pw.TextStyle(font: boldFont, fontSize: 18, color: PdfColors.green),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        "Thank you for your generous contribution",
                        style: pw.TextStyle(font: font, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 40),

                // Amount Section
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(20),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.grey100,
                    borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
                  ),
                  child: pw.Column(
                    children: [
                      pw.Text("AMOUNT DONATED", style: pw.TextStyle(font: font, fontSize: 10, color: PdfColors.grey700)),
                      pw.Text(
                        fmt.format(donation.amount),
                        style: pw.TextStyle(font: boldFont, fontSize: 32),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 40),

                // Details Table
                pw.Text("DONATION DETAILS", style: pw.TextStyle(font: boldFont, fontSize: 12)),
                pw.SizedBox(height: 10),
                _buildDetailRow("Donor Name", user?.username ?? "Valued Donor", font, boldFont),
                _buildDetailRow("Email", user?.email ?? "N/A", font, boldFont),
                _buildDetailRow("Date", date, font, boldFont),
                _buildDetailRow("Time", time, font, boldFont),
                _buildDetailRow("Type", donation.type == "POOL" ? "Global Emergency Pool" : "Direct Case Support", font, boldFont),
                _buildDetailRow("Purpose", donation.patientName, font, boldFont),
                _buildDetailRow("Hospital", donation.hospital, font, boldFont),

                pw.SizedBox(height: 30),
                pw.Divider(),
                pw.SizedBox(height: 20),

                // Blockchain Section
                pw.Container(
                  padding: const pw.EdgeInsets.all(15),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.amber200),
                    borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        "Blockchain Verification Hash",
                        style: pw.TextStyle(font: boldFont, fontSize: 10, color: PdfColors.amber900),
                      ),
                      pw.SizedBox(height: 5),
                      pw.Text(
                        donation.blockchainHash ?? "Transaction verification in progress...",
                        style: pw.TextStyle(fontSize: 8, color: PdfColors.grey800),
                      ),
                    ],
                  ),
                ),

                pw.Spacer(),
                pw.Center(
                  child: pw.Text(
                    "This is a computer-generated receipt and does not require a signature.",
                    style: pw.TextStyle(font: font, fontSize: 8, color: PdfColors.grey500),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    // Use Printing package to show the share/save sheet
    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'MedAid_Receipt_${donation.id}.pdf',
    );
  }

  static pw.Widget _buildDetailRow(String label, String value, pw.Font font, pw.Font boldFont) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: pw.TextStyle(font: font, fontSize: 11, color: PdfColors.grey700)),
          pw.Text(value, style: pw.TextStyle(font: boldFont, fontSize: 11)),
        ],
      ),
    );
  }
}
