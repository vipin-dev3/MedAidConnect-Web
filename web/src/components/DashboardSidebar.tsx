'use client';

import React from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { useAuth } from '@/context/AuthContext';
import { getRoleLabel } from '@/lib/auth-utils';
import {
  HeartHandshake,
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
  LogOut,
  ExternalLink,
  CheckCircle,
} from 'lucide-react';

interface SidebarItem {
  name: string;
  href: string;
  icon: React.ComponentType<{ className?: string }>;
}

export default function DashboardSidebar() {
  const pathname = usePathname();
  const { user, logout } = useAuth();

  if (!user) return null;

  // Determine items based on role
  let navItems: SidebarItem[] = [];

  if (user.role === 'DONOR') {
    navItems = [
      { name: 'Dashboard Overview', href: '/dashboard/donor', icon: LayoutDashboard },
      { name: 'Active Emergencies', href: '/dashboard/donor?tab=emergencies', icon: Activity },
      { name: 'My Donations', href: '/dashboard/donor?tab=donations', icon: Heart },
      { name: 'Notifications', href: '/dashboard/donor?tab=notifications', icon: Bell },
      { name: 'Submit Feedback', href: '/dashboard/donor?tab=feedback', icon: MessageSquare },
      { name: 'Donor Profile', href: '/dashboard/donor?tab=profile', icon: UserCheck },
    ];
  } else if (user.role === 'HOSPITAL_ADMIN') {
    navItems = [
      { name: 'Hospital Overview', href: '/dashboard/hospital', icon: LayoutDashboard },
      { name: 'Emergency Cases', href: '/dashboard/hospital?tab=cases', icon: Activity },
      { name: 'Manage Doctors', href: '/dashboard/hospital?tab=doctors', icon: Stethoscope },
      { name: 'Case Settlements', href: '/dashboard/hospital?tab=settlements', icon: CheckCircle },
      { name: 'Notifications', href: '/dashboard/hospital?tab=notifications', icon: Bell },
    ];
  } else if (user.role === 'REVIEW_ADMIN') {
    navItems = [
      { name: 'Review Queue', href: '/dashboard/review', icon: LayoutDashboard },
      { name: 'Approved Archive', href: '/dashboard/review?tab=approved', icon: FileCheck2 },
      { name: 'Review History', href: '/dashboard/review?tab=history', icon: ShieldCheck },
      { name: 'Notifications', href: '/dashboard/review?tab=notifications', icon: Bell },
    ];
  } else if (user.role === 'SUPER_ADMIN') {
    navItems = [
      { name: 'Platform Overview', href: '/dashboard/admin', icon: LayoutDashboard },
      { name: 'User Directory', href: '/dashboard/admin?tab=users', icon: Users },
      { name: 'Hospital Approvals', href: '/dashboard/admin?tab=hospitals', icon: Building2 },
      { name: 'Emergency Pool', href: '/dashboard/admin?tab=pool', icon: Coins },
      { name: 'Blockchain Ledger', href: '/dashboard/admin?tab=blockchain', icon: ShieldCheck },
      { name: 'Broadcast Alerts', href: '/dashboard/admin?tab=broadcast', icon: Send },
      { name: 'Platform Feedback', href: '/dashboard/admin?tab=feedback', icon: MessageSquare },
    ];
  }

  const roleLabel = getRoleLabel(user.role);

  return (
    <aside className="w-64 bg-white border-r border-neutral-200/80 flex flex-col justify-between shrink-0 min-h-screen sticky top-0">
      <div>
        {/* Brand */}
        <div className="p-5 border-b border-neutral-100 flex items-center justify-between">
          <Link href="/" className="flex items-center gap-2.5">
            <div className="w-9 h-9 rounded-xl gold-gradient flex items-center justify-center shadow-md shadow-amber-500/20">
              <HeartHandshake className="w-5 h-5 text-white" />
            </div>
            <div>
              <span className="font-extrabold text-base tracking-tight text-neutral-900 block leading-tight">
                MedAid<span className="text-amber-700">Connect</span>
              </span>
              <span className="text-[10px] uppercase font-bold text-neutral-400 tracking-wider">
                Healthcare Portal
              </span>
            </div>
          </Link>
        </div>

        {/* User Badge */}
        <div className="p-4 mx-3 my-3 bg-neutral-50/80 rounded-2xl border border-neutral-200/60">
          <div className="flex items-center gap-2.5">
            <div className="w-9 h-9 rounded-xl bg-amber-500/10 border border-amber-500/20 flex items-center justify-center text-amber-700 font-black text-sm">
              {user.username.slice(0, 2).toUpperCase()}
            </div>
            <div className="overflow-hidden">
              <span className="block text-xs font-bold text-neutral-900 truncate">
                {user.username}
              </span>
              <span className="inline-block px-1.5 py-0.5 rounded text-[10px] font-bold uppercase bg-amber-100/70 text-amber-800 tracking-wider">
                {roleLabel}
              </span>
            </div>
          </div>
        </div>

        {/* Navigation Items */}
        <nav className="px-3 space-y-1 mt-2">
          {navItems.map((item) => {
            const Icon = item.icon;
            const isActive = pathname === item.href.split('?')[0];

            return (
              <Link
                key={item.name}
                href={item.href}
                className={`flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-xs font-semibold transition-all ${
                  isActive
                    ? 'bg-amber-50 text-amber-900 font-bold border border-amber-200/60 shadow-xs'
                    : 'text-neutral-600 hover:text-neutral-900 hover:bg-neutral-50'
                }`}
              >
                <Icon className={`w-4 h-4 ${isActive ? 'text-amber-700' : 'text-neutral-400'}`} />
                <span>{item.name}</span>
              </Link>
            );
          })}
        </nav>
      </div>

      {/* Footer Controls */}
      <div className="p-3 border-t border-neutral-100 space-y-1">
        <Link
          href="/"
          className="flex items-center gap-2.5 px-3.5 py-2 rounded-xl text-xs font-medium text-neutral-600 hover:text-neutral-900 hover:bg-neutral-50 transition-colors"
        >
          <ExternalLink className="w-3.5 h-3.5 text-neutral-400" />
          <span>Public Website</span>
        </Link>
        <button
          onClick={logout}
          className="w-full flex items-center gap-2.5 px-3.5 py-2 rounded-xl text-xs font-medium text-red-600 hover:bg-red-50 transition-colors"
        >
          <LogOut className="w-3.5 h-3.5 text-red-500" />
          <span>Sign Out</span>
        </button>
      </div>
    </aside>
  );
}
