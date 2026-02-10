"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import Image from "next/image";
import { signup } from "@/lib/auth";

export default function SignupPage() {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);
  const router = useRouter();

  const handleSignup = async (e: React.FormEvent) => {
    e.preventDefault();
    setError("");
    setLoading(true);
    try {
      await signup({ email, password });
      router.push("/");
    } catch (err: any) {
      setError(err.response?.data?.message || "Signup failed");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen flex items-center justify-center bg-white">
      <div className="w-full max-w-sm px-6">
        <div
          className="text-center animate-blockUp"
          style={{ animationDelay: "0ms" }}
        >
          <Image
            src="/logo.png"
            alt="EcoCare"
            width={160}
            height={160}
            className="mx-auto mb-3 h-40 w-auto"
            priority
          />
        </div>

        <div
          className="text-center animate-blockUp"
          style={{ animationDelay: "120ms" }}
        >
          <h1 className="text-2xl font-semibold text-gray-900">
            Create an account
          </h1>
          <p className="text-sm text-gray-500 mt-1">
            Sign up to start using EcoCare
          </p>
        </div>

        <div className="animate-blockUp" style={{ animationDelay: "240ms" }}>
          <form onSubmit={handleSignup} className="mt-6 space-y-4">
            {error && (
              <div className="text-red-500 text-sm text-center bg-red-50 p-2 rounded border border-red-100 animate-in fade-in zoom-in-95">
                {error}
              </div>
            )}
            <input
              type="email"
              required
              placeholder="email@domain.com"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              className="w-full px-4 py-2 text-sm border border-gray-300 rounded-lg focus:outline-none focus:ring-1 focus:ring-black transition-all"
            />
            <input
              type="password"
              required
              placeholder="Password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              className="w-full px-4 py-2 text-sm border border-gray-300 rounded-lg focus:outline-none focus:ring-1 focus:ring-black transition-all"
            />

            <button
              type="submit"
              disabled={loading}
              className="w-full py-2 rounded-lg bg-black text-white text-sm font-medium hover:bg-gray-800 active:scale-95 transition-all disabled:opacity-50 disabled:cursor-not-allowed"
            >
              {loading ? "Signing up..." : "Sign up with email"}
            </button>
          </form>
        </div>

        <div className="animate-blockUp" style={{ animationDelay: "360ms" }}>
          <div className="flex items-center my-6">
            <div className="flex-1 h-px bg-gray-200" />
            <span className="px-3 text-xs text-gray-400">or continue with</span>
            <div className="flex-1 h-px bg-gray-200" />
          </div>
        </div>

        <div className="animate-blockUp" style={{ animationDelay: "480ms" }}>
          <button
            type="button"
            className="w-full py-2 rounded-lg bg-gray-100 text-sm font-medium flex items-center justify-center gap-2 hover:bg-gray-200 active:scale-95 transition-all"
          >
            <Image
              src="https://www.gstatic.com/firebasejs/ui/2.0.0/images/auth/google.svg"
              alt="Google"
              width={16}
              height={16}
              className="h-4 w-4"
            />
            Google
          </button>
        </div>

        <div className="animate-blockUp" style={{ animationDelay: "600ms" }}>
          <p className="mt-6 text-sm text-gray-600 text-center">
            Already have an account?{" "}
            <span
              onClick={() => router.push("/login")}
              className="text-black font-medium cursor-pointer hover:underline"
            >
              Sign in
            </span>
          </p>
        </div>

        <div className="animate-blockUp" style={{ animationDelay: "720ms" }}>
          <p className="mt-4 text-xs text-gray-500 text-center">
            By continuing, you agree to our{" "}
            <span className="text-gray-900 font-medium cursor-pointer hover:underline">
              Terms of Service
            </span>{" "}
            and{" "}
            <span className="text-gray-900 font-medium cursor-pointer hover:underline">
              Privacy Policy
            </span>
          </p>
        </div>
      </div>
    </div>
  );
}
