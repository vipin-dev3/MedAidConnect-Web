import React from 'react';
import {
  LayoutDashboard,
  Heart,
  Activity,
  Bell,
  MessageSquare,
  UserCheck,
  Building2,
  Stethoscope,
  FileCheck2,
  Users,
  ShieldCheck,
  Coins,
  Send,
  CheckCircle,
} from 'lucide-react';
import { UserRole } from '@/types';

export interface DashboardNavItem {
  name: string;
  mobileLabel: string;
  href: string;
  tab: string;
  icon: React.ComponentType<{ className?: string }>;
}

export function getDashboardNavItems(role?: UserRole | string): DashboardNavItem[] {
  if (role === 'DONOR') {
    return [
      { name: 'Dashboard Overview', mobileLabel: 'Overview', href: '/dashboard/donor', tab: 'overview', icon: LayoutDashboard },
      { name: 'Active Emergencies', mobileLabel: 'Cases', href: '/dashboard/donor?tab=emergencies', tab: 'emergencies', icon: Activity },
      { name: 'My Donations', mobileLabel: 'Donations', href: '/dashboard/donor?tab=donations', tab: 'donations', icon: Heart },
      { name: 'Notifications', mobileLabel: 'Alerts', href: '/dashboard/donor?tab=notifications', tab: 'notifications', icon: Bell },
      { name: 'Submit Feedback', mobileLabel: 'Feedback', href: '/dashboard/donor?tab=feedback', tab: 'feedback', icon: MessageSquare },
      { name: 'Donor Profile', mobileLabel: 'Profile', href: '/dashboard/donor?tab=profile', tab: 'profile', icon: UserCheck },
    ];
  }

  if (role === 'HOSPITAL_ADMIN') {
    return [
      { name: 'Hospital Overview', mobileLabel: 'Overview', href: '/dashboard/hospital', tab: 'overview', icon: LayoutDashboard },
      { name: 'Emergency Cases', mobileLabel: 'Cases', href: '/dashboard/hospital?tab=cases', tab: 'cases', icon: Activity },
      { name: 'Manage Doctors', mobileLabel: 'Doctors', href: '/dashboard/hospital?tab=doctors', tab: 'doctors', icon: Stethoscope },
      { name: 'Case Settlements', mobileLabel: 'Settle', href: '/dashboard/hospital?tab=settlements', tab: 'settlements', icon: CheckCircle },
      { name: 'Notifications', mobileLabel: 'Alerts', href: '/dashboard/hospital?tab=notifications', tab: 'notifications', icon: Bell },
    ];
  }

  if (role === 'REVIEW_ADMIN') {
    return [
      { name: 'Review Queue', mobileLabel: 'Queue', href: '/dashboard/review', tab: 'queue', icon: LayoutDashboard },
      { name: 'Approved Archive', mobileLabel: 'Approved', href: '/dashboard/review?tab=approved', tab: 'approved', icon: FileCheck2 },
      { name: 'Review History', mobileLabel: 'History', href: '/dashboard/review?tab=history', tab: 'history', icon: ShieldCheck },
      { name: 'Notifications', mobileLabel: 'Alerts', href: '/dashboard/review?tab=notifications', tab: 'notifications', icon: Bell },
    ];
  }

  if (role === 'SUPER_ADMIN') {
    return [
      { name: 'Platform Overview', mobileLabel: 'Overview', href: '/dashboard/admin', tab: 'overview', icon: LayoutDashboard },
      { name: 'User Directory', mobileLabel: 'Users', href: '/dashboard/admin?tab=users', tab: 'users', icon: Users },
      { name: 'Hospital Approvals', mobileLabel: 'Hospitals', href: '/dashboard/admin?tab=hospitals', tab: 'hospitals', icon: Building2 },
      { name: 'Emergency Pool', mobileLabel: 'Pool', href: '/dashboard/admin?tab=pool', tab: 'pool', icon: Coins },
      { name: 'Blockchain Ledger', mobileLabel: 'Ledger', href: '/dashboard/admin?tab=blockchain', tab: 'blockchain', icon: ShieldCheck },
      { name: 'Broadcast Alerts', mobileLabel: 'Broadcast', href: '/dashboard/admin?tab=broadcast', tab: 'broadcast', icon: Send },
      { name: 'Platform Feedback', mobileLabel: 'Feedback', href: '/dashboard/admin?tab=feedback', tab: 'feedback', icon: MessageSquare },
    ];
  }

  return [];
}

export function getDefaultTabForRole(role?: UserRole | string): string {
  if (role === 'REVIEW_ADMIN') return 'queue';
  return 'overview';
}
