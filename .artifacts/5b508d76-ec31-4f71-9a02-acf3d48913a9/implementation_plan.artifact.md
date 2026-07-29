# Fix Share Button and View Receipt Workflow

This plan addresses two user requests: making the "Share" button work on the donation receipt screen and enabling the "View Receipt" button on the payment success screen.

## Proposed Changes

### 1. Backend: Enhanced Payment Verification Response

#### [MODIFY] [donations/views.py](file:///C:/Users/avata/MedAidConnect/donations/views.py)
- Update `VerifyPaymentView` to return the serialized data of the newly created donation (either `PoolDonation` or `EmergencyDonation`) in a format compatible with `DonationHistoryModel`.

### 2. Frontend: Service and Model Updates

#### [MODIFY] [donation_service.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/services/donation_service.dart)
- Update `verifyPayment` to return a `Future<DonationHistoryModel>`.

### 3. Frontend: Payment Success Redesign

#### [MODIFY] [payment_success_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/donation/payment_success_screen.dart)
- Accept `DonationHistoryModel donation` and `UserModel? user` in the constructor.
- Implement the "View Receipt" button's `onPressed` to navigate to `DonationReceiptScreen`.

### 4. Frontend: Donation Flow Integration

#### [MODIFY] [donation_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/donation/donation_screen.dart)
#### [MODIFY] [general_pool_donation_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/donation/general_pool_donation_screen.dart)
- Capture the `DonationHistoryModel` returned from `verifyPayment`.
- Fetch the user profile from `AuthService`.
- Pass both to the `PaymentSuccessScreen`.

### 5. Frontend: Receipt Screen Improvements

#### [MODIFY] [donation_receipt_screen.dart](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens/profile/donation_receipt_screen.dart)
- Update the "Share" button to trigger `PdfService.generateAndDownloadReceipt`, as it opens the native share sheet which supports sharing via other apps.

## Verification Plan

### Manual Verification
1.  **Donation Flow**: Perform a donation (direct or pool). Verify that on the "Payment Successful" screen, clicking **"View Receipt"** successfully takes you to the detailed receipt screen.
2.  **Share Feature**: On any receipt screen, click the **"Share"** button. Verify that the native system share/save sheet appears and a PDF is generated.
3.  **Cross-Check**: Ensure all data on the receipt matches the transaction performed.
