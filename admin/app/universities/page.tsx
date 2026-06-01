"use client";

import {
  addDoc,
  collection,
  deleteDoc,
  doc,
  getDocs,
  serverTimestamp,
  updateDoc,
} from "firebase/firestore";
import { getDownloadURL, ref, uploadBytes } from "firebase/storage";
import { useEffect, useRef, useState } from "react";
import { AdminShell } from "../../components/AdminShell";
import { db, storage } from "../../lib/firebase";

type Major = { name: string; fees: string; minScore: string };

type Uni = {
  id: string;
  name?: string;
  city?: string;
  country?: string;
  type?: string;
  description?: string;
  website?: string;
  logoUrl?: string;
  coverUrl?: string;
  galleryUrls?: string[];
  majors?: { name: string; fees: number | string; minScore?: number }[];
  active?: boolean;
};

const emptyForm = {
  name: "",
  city: "",
  country: "مصر",
  type: "خاصة",
  description: "",
  website: "",
  active: true,
};

export default function UniversitiesPage() {
  const [items, setItems] = useState<Uni[]>([]);
  const [form, setForm] = useState(emptyForm);
  const [majors, setMajors] = useState<Major[]>([]);
  const [majorDraft, setMajorDraft] = useState<Major>({ name: "", fees: "", minScore: "" });
  const [editingId, setEditingId] = useState<string | null>(null);
  const [saving, setSaving] = useState(false);
  const logoRef = useRef<HTMLInputElement>(null);
  const coverRef = useRef<HTMLInputElement>(null);
  const galleryRef = useRef<HTMLInputElement>(null);
  const [logoFile, setLogoFile] = useState<File | null>(null);
  const [coverFile, setCoverFile] = useState<File | null>(null);
  const [galleryFiles, setGalleryFiles] = useState<File[]>([]);

  const load = () => {
    getDocs(collection(db(), "universities")).then((snap) =>
      setItems(snap.docs.map((d) => ({ id: d.id, ...(d.data() as Uni) }))),
    );
  };

  useEffect(() => {
    load();
  }, []);

  const upload = async (uniId: string, path: string, file: File) => {
    const r = ref(storage(), `universities/${uniId}/${path}`);
    await uploadBytes(r, file);
    return getDownloadURL(r);
  };

  const addMajor = () => {
    if (!majorDraft.name.trim()) return;
    setMajors([...majors, { ...majorDraft }]);
    setMajorDraft({ name: "", fees: "", minScore: "" });
  };

  const majorsPayload = () =>
    majors.map((m) => ({
      name: m.name.trim(),
      fees: Number(m.fees) || m.fees,
      ...(m.minScore ? { minScore: Number(m.minScore) || m.minScore } : {}),
    }));

  const tuitionRange = () => {
    const nums = majors.map((m) => Number(m.fees)).filter((n) => !Number.isNaN(n));
    if (!nums.length) return { tuitionMin: null, tuitionMax: null };
    return { tuitionMin: Math.min(...nums), tuitionMax: Math.max(...nums) };
  };

  const save = async () => {
    if (!form.name.trim()) return;
    setSaving(true);
    const { tuitionMin, tuitionMax } = tuitionRange();
    const payload = {
      name: form.name.trim(),
      city: form.city.trim(),
      country: form.country.trim(),
      type: form.type,
      description: form.description.trim(),
      website: form.website.trim() || null,
      majors: majorsPayload(),
      tuitionMin,
      tuitionMax,
      active: form.active,
      emoji: form.type === "دولية" ? "🌍" : "🏛️",
      galleryUrls: [] as string[],
    };
    try {
      let uniId = editingId;
      if (editingId) {
        await updateDoc(doc(db(), "universities", editingId), payload);
      } else {
        const refDoc = await addDoc(collection(db(), "universities"), {
          ...payload,
          createdAt: serverTimestamp(),
        });
        uniId = refDoc.id;
      }
      if (!uniId) return;

      const updates: Record<string, unknown> = {};
      if (logoFile) updates.logoUrl = await upload(uniId, "logo.jpg", logoFile);
      if (coverFile) updates.coverUrl = await upload(uniId, "cover.jpg", coverFile);
      const galleryUrls: string[] = [];
      for (let i = 0; i < galleryFiles.length; i++) {
        galleryUrls.push(await upload(uniId, `gallery_${i}.jpg`, galleryFiles[i]));
      }
      if (galleryUrls.length) updates.galleryUrls = galleryUrls;

      if (Object.keys(updates).length) {
        await updateDoc(doc(db(), "universities", uniId), updates);
      }

      setForm(emptyForm);
      setMajors([]);
      setEditingId(null);
      setLogoFile(null);
      setCoverFile(null);
      setGalleryFiles([]);
      load();
    } finally {
      setSaving(false);
    }
  };

  const edit = (u: Uni) => {
    setEditingId(u.id);
    setForm({
      name: u.name ?? "",
      city: u.city ?? "",
      country: u.country ?? "مصر",
      type: u.type ?? "خاصة",
      description: u.description ?? "",
      website: u.website ?? "",
      active: u.active !== false,
    });
    setMajors(
      (u.majors ?? []).map((m) => ({
        name: m.name,
        fees: String(m.fees ?? ""),
        minScore: m.minScore != null ? String(m.minScore) : "",
      })),
    );
  };

  return (
    <AdminShell>
      <h1 className="text-2xl font-bold mb-4">إدارة الجامعات</h1>

      <div className="bg-white border rounded-xl p-4 mb-6 space-y-4">
        <h2 className="font-semibold">{editingId ? "تعديل جامعة" : "إضافة جامعة"}</h2>

        <div className="grid md:grid-cols-3 gap-3">
          <label className="border rounded-lg p-3 text-center cursor-pointer">
            <div className="text-sm font-medium mb-1">شعار / بروفايل</div>
            <input
              ref={logoRef}
              type="file"
              accept="image/*"
              className="hidden"
              onChange={(e) => setLogoFile(e.target.files?.[0] ?? null)}
            />
            <button type="button" className="text-amber-600 text-sm" onClick={() => logoRef.current?.click()}>
              {logoFile ? logoFile.name : "اختر صورة"}
            </button>
          </label>
          <label className="border rounded-lg p-3 text-center cursor-pointer md:col-span-2">
            <div className="text-sm font-medium mb-1">صورة الغلاف</div>
            <input
              ref={coverRef}
              type="file"
              accept="image/*"
              className="hidden"
              onChange={(e) => setCoverFile(e.target.files?.[0] ?? null)}
            />
            <button type="button" className="text-amber-600 text-sm" onClick={() => coverRef.current?.click()}>
              {coverFile ? coverFile.name : "اختر صورة"}
            </button>
          </label>
          <label className="border rounded-lg p-3 text-center cursor-pointer md:col-span-3">
            <div className="text-sm font-medium mb-1">صور التفاصيل (عدة صور)</div>
            <input
              ref={galleryRef}
              type="file"
              accept="image/*"
              multiple
              className="hidden"
              onChange={(e) => setGalleryFiles(Array.from(e.target.files ?? []))}
            />
            <button type="button" className="text-amber-600 text-sm" onClick={() => galleryRef.current?.click()}>
              {galleryFiles.length ? `${galleryFiles.length} صورة` : "اختر صور"}
            </button>
          </label>
        </div>

        <div className="grid md:grid-cols-2 gap-3">
          <input className="border rounded-lg p-2" placeholder="اسم الجامعة" value={form.name} onChange={(e) => setForm({ ...form, name: e.target.value })} />
          <input className="border rounded-lg p-2" placeholder="المدينة" value={form.city} onChange={(e) => setForm({ ...form, city: e.target.value })} />
          <input className="border rounded-lg p-2" placeholder="الدولة" value={form.country} onChange={(e) => setForm({ ...form, country: e.target.value })} />
          <select className="border rounded-lg p-2" value={form.type} onChange={(e) => setForm({ ...form, type: e.target.value })}>
            <option value="خاصة">خاصة</option>
            <option value="أهلية">أهلية</option>
            <option value="دولية">دولية</option>
          </select>
          <input className="border rounded-lg p-2 md:col-span-2" placeholder="الموقع" value={form.website} onChange={(e) => setForm({ ...form, website: e.target.value })} />
          <textarea className="border rounded-lg p-2 md:col-span-2" placeholder="الوصف" rows={3} value={form.description} onChange={(e) => setForm({ ...form, description: e.target.value })} />
        </div>

        <div className="border-t pt-4">
          <h3 className="font-medium mb-2">الكليات — الحد الأدنى لكل كلية</h3>
          <div className="grid md:grid-cols-3 gap-2 mb-2">
            <input className="border rounded-lg p-2" placeholder="اسم الكلية" value={majorDraft.name} onChange={(e) => setMajorDraft({ ...majorDraft, name: e.target.value })} />
            <input className="border rounded-lg p-2" placeholder="الحد الأدنى %" value={majorDraft.minScore} onChange={(e) => setMajorDraft({ ...majorDraft, minScore: e.target.value })} />
            <input className="border rounded-lg p-2" placeholder="المصاريف" value={majorDraft.fees} onChange={(e) => setMajorDraft({ ...majorDraft, fees: e.target.value })} />
          </div>
          <button type="button" onClick={addMajor} className="text-sm text-blue-600 mb-2">
            + إضافة كلية
          </button>
          <ul className="text-sm space-y-1">
            {majors.map((m, i) => (
              <li key={i} className="flex justify-between bg-slate-50 p-2 rounded">
                <button type="button" className="text-red-500" onClick={() => setMajors(majors.filter((_, j) => j !== i))}>
                  حذف
                </button>
                <span>
                  {m.name} — حد {m.minScore || "—"}% — {m.fees} ج
                </span>
              </li>
            ))}
          </ul>
        </div>

        <div className="flex gap-2">
          <button type="button" onClick={save} disabled={saving} className="bg-amber-500 px-4 py-2 rounded-lg font-semibold">
            {saving ? "..." : editingId ? "حفظ" : "إضافة"}
          </button>
          {editingId && (
            <button type="button" onClick={() => { setEditingId(null); setForm(emptyForm); setMajors([]); }} className="border px-4 py-2 rounded-lg">
              إلغاء
            </button>
          )}
        </div>
      </div>

      <div className="grid md:grid-cols-2 gap-4">
        {items.map((u) => (
          <div key={u.id} className="bg-white border rounded-xl overflow-hidden">
            {u.coverUrl && <img src={u.coverUrl} alt="" className="w-full h-28 object-cover" />}
            <div className="p-4 flex gap-3">
              {u.logoUrl ? (
                <img src={u.logoUrl} alt="" className="w-14 h-14 rounded-full object-cover border" />
              ) : (
                <div className="w-14 h-14 rounded-full bg-slate-100 flex items-center justify-center text-2xl">🏛️</div>
              )}
              <div className="flex-1">
                <div className="font-semibold">{u.name}</div>
                <div className="text-sm text-slate-500">
                  {u.city} · {u.type}
                </div>
                {(u.majors?.length ?? 0) > 0 && (
                  <div className="text-xs mt-1 text-slate-600">{u.majors!.length} كلية/تخصص</div>
                )}
              </div>
            </div>
            <div className="px-4 pb-4 flex gap-2">
              <button type="button" onClick={() => edit(u)} className="text-sm text-blue-600">
                تعديل
              </button>
              <button type="button" onClick={() => deleteDoc(doc(db(), "universities", u.id)).then(load)} className="text-sm text-red-600">
                حذف
              </button>
            </div>
          </div>
        ))}
      </div>
    </AdminShell>
  );
}
