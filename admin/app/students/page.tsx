"use client";

import { collection, getDocs, orderBy, query } from "firebase/firestore";
import { useEffect, useState } from "react";
import { AdminShell } from "../../components/AdminShell";
import { db } from "../../lib/firebase";

type AppRow = { id: string; studentName?: string; universityName?: string; major?: string; status?: string };

export default function StudentsPage() {
  const [rows, setRows] = useState<AppRow[]>([]);

  useEffect(() => {
    getDocs(query(collection(db(), "applications"), orderBy("createdAt", "desc")))
      .then((snap) => setRows(snap.docs.map((d) => ({ id: d.id, ...(d.data() as AppRow) }))))
      .catch(() => setRows([]));
  }, []);

  return (
    <AdminShell>
      <h1 className="text-2xl font-bold mb-4">الطلاب والطلبات</h1>
      <div className="bg-white rounded-xl border overflow-hidden">
        <table className="w-full text-sm">
          <thead className="bg-slate-100 text-right">
            <tr>
              <th className="p-3">الطالب</th>
              <th className="p-3">الجامعة</th>
              <th className="p-3">التخصص</th>
              <th className="p-3">الحالة</th>
            </tr>
          </thead>
          <tbody>
            {rows.map((r) => (
              <tr key={r.id} className="border-t">
                <td className="p-3">{r.studentName}</td>
                <td className="p-3">{r.universityName}</td>
                <td className="p-3">{r.major}</td>
                <td className="p-3">{r.status}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </AdminShell>
  );
}
