import "./globals.css";
import type { ReactNode } from "react";

export const metadata = {
  title: "GoUni Admin",
  description: "GoUni admission management admin dashboard",
};

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="ar" dir="rtl">
      <body className="bg-slate-50 text-slate-900">{children}</body>
    </html>
  );
}

