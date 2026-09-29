import { UserRole } from '@/types';

export function getDashboardPath(role?: UserRole | string): string {
  switch (role) {
    case 'HOSPITAL_ADMIN':
      return '/dashboard/hospital';
    case 'REVIEW_ADMIN':
      return '/dashboard/review';
    case 'SUPER_ADMIN':
      return '/dashboard/admin';
    case 'DONOR':
      return '/dashboard/donor';
    default:
      return '/dashboard/donor';
  }
}

export function getRoleLabel(role?: UserRole | string): string {
  switch (role) {
    case 'HOSPITAL_ADMIN':
      return 'Hospital Administrator';
    case 'REVIEW_ADMIN':
      return 'Review Administrator';
    case 'SUPER_ADMIN':
      return 'Super Administrator';
    case 'DONOR':
      return 'Donor';
    default:
      return 'Member';
  }
}
