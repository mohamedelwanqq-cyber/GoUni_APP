"use client";

import { collection, doc, getDocs, updateDoc } from "firebase/firestore";
import { useEffect, useState } from "react";
import { AdminShell } from "../../components/AdminShell";
import { db } from "../../lib/firebase";

type Payment = {
  id: string;
  label?: string;
  amount?: number;
  status?: string;
  studentId?: string;
  receiptUrl?: string;
};

export default function PaymentsPage() {
  const [items, setItems] = useState<Payment[]>([]);

  async function load() {
    const snap = await getDocs(collection(db(), "payments"));
    setItems(snap.docs.map((d) => ({ id: d.id, ...(d.data() as Payment) })));
  }

  useEffect(() => {
    load();
  }, []);

  async function verify(id: string, approved: boolean) {
    await updateDoc(doc(db(), "payments", id), {
      status: approved ? "paid" : "rejected",
      verifiedAt: new Date(),
    });
    await load();
  }

  return (
    <AdminShell>
      <h1 className="text-2xl font-bold mb-4">المدفوعات</h1>
      <div className="space-y-3">
        {items.map((p) => (
          <div key={p.id} className="bg-white border rounded-xl p-4 flex justify-between items-center">
            <div className="text-right">
              <div className="font-semibold">{p.label}</div>
              <div className="text-sm text-slate-500">
                {p.amount} ج · {p.status}
              </div>
              {p.receiptUrl && (
                <a href={p.receiptUrl} target="_blank" className="text-sm text-blue-600">
                  عرض الإيصال
                </a>
              )}
            </div>
            {p.status === "pending_verification" && (
              <div className="flex gap-2">
                <button
                  onClick={() => verify(p.id, false)}
                  className="px-3 py-1 rounded bg-red-100 text-red-700 text-sm"
                >
                  رفض
                </button>
                <button
                  onClick={() => verify(p.id, true)}
                  className="px-3 py-1 rounded bg-green-100 text-green-700 text-sm"
                >
                  قبول
                </button>
              </div>
            )}
          </div>
        ))}
      </div>
    </AdminShell>
  );
}
