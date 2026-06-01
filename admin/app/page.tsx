"use client";

import { collection, getCountFromServer, getDocs, query, where } from "firebase/firestore";
import { useEffect, useState } from "react";
import { AdminShell } from "../components/AdminShell";
import { db } from "../lib/firebase";

type Stats = {
  students: number;
  applications: number;
  pendingReceipts: number;
  revenue: number;
};

export default function DashboardPage() {
  const [stats, setStats] = useState<Stats | null>(null);

  useEffect(() => {
    async function load() {
      const firestore = db();
      const studentsQ = query(collection(firestore, "users"), where("role", "==", "student"));
      const [studentsSnap, appsSnap, paymentsSnap] = await Promise.all([
        getCountFromServer(studentsQ),
        getCountFromServer(collection(firestore, "applications")),
        getDocs(collection(firestore, "payments")),
      ]);

      let revenue = 0;
      let pendingReceipts = 0;
      paymentsSnap.forEach((doc) => {
        const p = doc.data();
        if (p.status === "paid") revenue += Number(p.amount || 0);
        if (p.status === "pending_verification") pendingReceipts += 1;
      });

      setStats({
        students: studentsSnap.data().count,
        applications: appsSnap.data().count,
        pendingReceipts,
        revenue,
      });
    }
    load();
  }, []);

  return (
    <AdminShell>
      <h1 className="text-2xl font-bold text-slate-800 mb-6">لوحة التحكم</h1>
      <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
        <Kpi title="الطلاب" value={stats?.students ?? "—"} />
        <Kpi title="الطلبات" value={stats?.applications ?? "—"} />
        <Kpi title="إيصالات قيد المراجعة" value={stats?.pendingReceipts ?? "—"} />
        <Kpi title="الإيرادات (مدفوع)" value={stats ? `${stats.revenue} ج` : "—"} />
      </div>
    </AdminShell>
  );
}

function Kpi({ title, value }: { title: string; value: string | number }) {
  return (
    <div className="bg-white rounded-xl border p-5 shadow-sm">
      <div className="text-sm text-slate-500">{title}</div>
      <div className="text-2xl font-bold text-[#0B1F3A] mt-2">{value}</div>
    </div>
  );
}
