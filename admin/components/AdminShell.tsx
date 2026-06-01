"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import type { ReactNode } from "react";

const links = [
  { href: "/", label: "لوحة التحكم" },
  { href: "/students", label: "الطلاب" },
  { href: "/payments", label: "المدفوعات" },
  { href: "/universities", label: "الجامعات" },
];

export function AdminShell({ children }: { children: ReactNode }) {
  const pathname = usePathname();

  return (
    <div className="min-h-screen flex">
      <aside className="hidden md:flex w-64 bg-[#0B1F3A] text-white flex-col">
        <div className="px-6 py-5 border-b border-white/10 font-semibold">GoUni Admin</div>
        <nav className="flex-1 p-4 space-y-1">
          {links.map((l) => (
            <Link
              key={l.href}
              href={l.href}
              className={`block rounded-lg px-3 py-2 text-sm ${
                pathname === l.href ? "bg-white/15 text-[#D4AF37]" : "text-white/80 hover:bg-white/10"
              }`}
            >
              {l.label}
            </Link>
          ))}
        </nav>
      </aside>
      <main className="flex-1 flex flex-col bg-slate-50">
        <header className="h-14 border-b bg-white flex items-center px-6 text-sm font-medium text-slate-700">
          GoUni · لوحة الإدارة
        </header>
        <div className="flex-1 p-6">{children}</div>
      </main>
    </div>
  );
}
