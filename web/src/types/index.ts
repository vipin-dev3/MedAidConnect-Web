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
