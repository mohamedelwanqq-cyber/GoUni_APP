"use client";

import { signInWithEmailAndPassword } from "firebase/auth";
import { useRouter } from "next/navigation";
import { useState } from "react";
import { auth } from "../../lib/firebase";

export default function LoginPage() {
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");

  async function onSubmit(e: React.FormEvent) {
    e.preventDefault();
    setError("");
    try {
      await signInWithEmailAndPassword(auth(), email, password);
      router.push("/");
    } catch {
      setError("فشل تسجيل الدخول");
    }
  }

  return (
    <div className="min-h-screen flex items-center justify-center bg-[#0B1F3A]">
      <form onSubmit={onSubmit} className="w-full max-w-md bg-white rounded-2xl p-8 shadow-xl space-y-4">
        <h1 className="text-xl font-bold text-[#0B1F3A]">دخول الأدمن</h1>
        <input
          className="w-full border rounded-lg px-3 py-2"
          placeholder="الإيميل"
          value={email}
          onChange={(e) => setEmail(e.target.value)}
        />
        <input
          type="password"
          className="w-full border rounded-lg px-3 py-2"
          placeholder="كلمة المرور"
          value={password}
          onChange={(e) => setPassword(e.target.value)}
        />
        {error && <p className="text-red-600 text-sm">{error}</p>}
        <button type="submit" className="w-full bg-[#D4AF37] text-[#0B1F3A] font-semibold py-2 rounded-lg">
          دخول
        </button>
      </form>
    </div>
  );
}
