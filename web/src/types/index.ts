export type UserRole = 'DONOR' | 'HOSPITAL_ADMIN' | 'REVIEW_ADMIN' | 'SUPER_ADMIN';

export interface User {
  id: string;
  username: string;
  email: string;
  phone?: string;
  role: UserRole;
  is_verified: boolean;
  first_name?: string;
  last_name?: string;
}

export interface Emergency {
  id: string;
  hospital_id: string;
  hospital_name: string;
  patient_name: string;
  disease: string;
  amount_needed: number;
  amount_raised: number;
  amount_direct: number;
  amount_pool: number;
  priority: 'CRITICAL' | 'HIGH' | 'MEDIUM' | 'LOW';
  status: 'PENDING' | 'UNDER_REVIEW' | 'APPROVED' | 'FUNDED' | 'REJECTED' | 'CLOSED';
  created_at: string;
  ai_verified?: boolean;
  verification_score?: number;
  recovery_image_url?: string;
  thank_you_note?: string;
}

export interface PoolStatus {
  current_balance: number;
  total_received: number;
  total_disbursed: number;
  max_capacity: number;
  fill_percentage: number;
}

export interface BlockchainLog {
  type: string;
  donor?: string;
  emergency?: string;
  hospital?: string;
  amount: number;
  timestamp: number;
  tx_hash: string;
  status: string;
  approved_by?: string;
}

export interface DonorStats {
  pool_donations: number;
  emergency_donations: number;
  total_donated: number;
  lives_impacted: number;
  hospitals_supported: number;
  total_donations_count: number;
}

export interface RazorpayPaymentResponse {
  razorpay_order_id: string;
  razorpay_payment_id: string;
  razorpay_signature: string;
}

export interface RazorpayCheckoutOptions {
  key: string;
  amount: number;
  currency: string;
  name: string;
  description: string;
  order_id: string;
  prefill?: {
    name?: string;
    email?: string;
  };
  theme?: {
    color?: string;
  };
  handler: (response: RazorpayPaymentResponse) => void | Promise<void>;
}

export interface RazorpayInstance {
  open: () => void;
}

declare global {
  interface Window {
    Razorpay?: new (options: RazorpayCheckoutOptions) => RazorpayInstance;
  }
}

export interface NotificationItem {
  id: string;
  title: string;
  message: string;
  is_read: boolean;
  created_at: string;
}

export interface FeedbackItem {
  id: string;
  subject: string;
  category?: string;
  message: string;
  user_role?: string;
  username?: string;
  is_read?: boolean;
  admin_response?: string;
  created_at: string;
}

export interface HospitalRecord {
  id: string;
  name: string;
  registration_number: string;
  contact_email: string;
  contact_phone: string;
  address?: string;
  verified: boolean;
  verification_status: string;
  license_file?: string;
  created_at?: string;
}

export interface MedicalDocumentItem {
  id: string;
  emergency_request?: string;
  document_type: string;
  file?: string;
  ipfs_cid?: string;
  blockchain_hash?: string;
  extracted_text?: string;
  created_at?: string;
}

export interface DonationHistoryRow {
  id?: string;
  patient_name: string;
  hospital: string;
  amount: number;
  type: string;
  payment_status: string;
  blockchain_transaction_hash?: string;
  created_at: string;
}

export interface DoctorRecord {
  id: string;
  doctor_name: string;
  registration_number: string;
  department: string;
  signature_image?: string;
}

export interface HospitalStats {
  active_cases: number;
  total_raised: number;
  total_cases?: number;
}

export interface AdminRevenueStats {
  total_revenue: number;
}

export interface AdminKPIStats {
  avg_funding_time?: string;
  verification_efficiency?: string;
}

export interface AdminUserRecord extends User {
  donated?: string;
}

export interface ChatbotAction {
  label: string;
  href: string;
}

export interface ChatbotMessage {
  id: string;
  role: 'user' | 'assistant';
  content: string;
  actions?: ChatbotAction[];
  engine?: 'gemini' | 'fallback';
}

export interface ChatbotApiResponse {
  reply: string;
  engine: 'gemini' | 'fallback';
  role: string;
  actions: ChatbotAction[];
  suggestions: string[];
}
