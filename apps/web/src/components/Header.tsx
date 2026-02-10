"use client";

import {
  ArrowPathIcon,
  MagnifyingGlassIcon,
  ShareIcon,
} from "@heroicons/react/24/outline";
import { useRouter } from "next/navigation";
import html2canvas from "html2canvas";
import Image from "next/image";
import { useState, useRef, useEffect } from "react";
import api from "@/lib/api";

interface HeaderProps {
  onRefresh?: () => void;
  variant?: "default" | "settings";
}

const Header = ({ onRefresh, variant = "default" }: HeaderProps) => {
  const [refreshing, setRefreshing] = useState(false);
  const [profileOpen, setProfileOpen] = useState(false);
  const [shareOpen, setShareOpen] = useState(false);
  const [userImage, setUserImage] = useState("/images/profile-placeholder.jpg");

  const router = useRouter();
  const profileRef = useRef<HTMLDivElement>(null);
  const shareRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    async function fetchUser() {
      try {
        const { data } = await api.get("/user/profile");
        if (data.image) {
          setUserImage(data.image);
        }
      } catch (err) {
        console.error("Header profile fetch error:", err);
      }
    }
    fetchUser();
  }, []);

  const handleRefreshClick = () => {
    if (refreshing) return;
    setRefreshing(true);
    onRefresh?.();
    setTimeout(() => setRefreshing(false), 800);
  };

  const captureDashboard = async () => {
    const target = document.getElementById("dashboard-capture");
    if (!target) throw new Error("Capture target not found");

    return await html2canvas(target, {
      scale: 2,
      backgroundColor: "#ffffff",
      useCORS: true,
    });
  };

  const handleDownload = async () => {
    const canvas = await captureDashboard();
    const link = document.createElement("a");
    link.download = "dashboard.png";
    link.href = canvas.toDataURL("image/png");
    link.click();
    setShareOpen(false);
  };

  const handleCopy = async () => {
    const canvas = await captureDashboard();
    const blob = await new Promise<Blob | null>((res) => canvas.toBlob(res));
    if (blob) {
      await navigator.clipboard.write([
        new ClipboardItem({ "image/png": blob }),
      ]);
    }
    setShareOpen(false);
  };

  const handleShare = async () => {
    const canvas = await captureDashboard();
    const blob = await new Promise<Blob | null>((res) => canvas.toBlob(res));
    if (blob) {
      const file = new File([blob], "dashboard.png", { type: "image/png" });
      if (navigator.canShare?.({ files: [file] })) {
        await navigator.share({
          files: [file],
          title: "Dashboard Snapshot",
        });
      } else {
        alert("System sharing not supported on this device");
      }
    }
    setShareOpen(false);
  };

  useEffect(() => {
    const handler = (e: MouseEvent) => {
      if (
        profileRef.current &&
        !profileRef.current.contains(e.target as Node)
      ) {
        setProfileOpen(false);
      }
      if (shareRef.current && !shareRef.current.contains(e.target as Node)) {
        setShareOpen(false);
      }
    };
    document.addEventListener("mousedown", handler);
    return () => document.removeEventListener("mousedown", handler);
  }, []);

  return (
    <header className="h-16 w-full bg-white border-b border-gray-200 relative z-50">
      <div className="h-full flex items-center px-6">
        <div
          className="flex items-center cursor-pointer"
          onClick={() => router.push("/")}
        >
          <Image
            src="/logo.png"
            alt="Logo"
            width={56}
            height={56}
            className="h-14 w-auto"
            priority
          />
          <p className="ml-3 text-lg font-semibold text-gray-800">
            EcoCare Dashboard
          </p>
        </div>

        <div className="absolute left-1/2 -translate-x-1/2">
          {variant === "settings" ? (
            <button
              onClick={() => router.push("/")}
              className="px-4 py-1.5 text-sm rounded-lg bg-gray-100 hover:bg-gray-200"
            >
              ← Back to Dashboard
            </button>
          ) : (
            <div className="relative">
              <MagnifyingGlassIcon className="h-5 w-5 text-gray-400 absolute left-3 top-1/2 -translate-y-1/2" />
              <input
                placeholder="Search..."
                className="pl-10 pr-4 py-2 w-80 text-sm border border-gray-300 rounded-lg focus:ring-2 focus:ring-black outline-none transition-all"
                onKeyDown={(e) => {
                  if (e.key === "Enter") {
                    const query = (e.target as HTMLInputElement).value.trim();
                    if (query) {
                      router.push(
                        `/history?search=${encodeURIComponent(query)}`,
                      );
                    }
                  }
                }}
              />
            </div>
          )}
        </div>

        <div className="ml-auto flex items-center gap-4">
          <button
            onClick={handleRefreshClick}
            className="w-9 h-9 flex items-center justify-center rounded-md bg-gray-100 hover:bg-gray-200 transition-colors"
          >
            <ArrowPathIcon
              className={`h-5 w-5 ${refreshing ? "animate-spin" : ""}`}
            />
          </button>

          <div className="relative" ref={shareRef}>
            <button
              onClick={() => setShareOpen(!shareOpen)}
              className="px-4 py-2 text-sm font-semibold rounded-md bg-black text-white hover:bg-gray-800 flex items-center gap-2 transition-colors"
            >
              <ShareIcon className="h-4 w-4" />
              Share
            </button>
            {shareOpen && (
              <div className="absolute right-0 mt-3 w-52 bg-white border border-gray-200 rounded-lg shadow-lg overflow-hidden animate-in fade-in zoom-in-95 duration-200">
                <button
                  onClick={handleDownload}
                  className="w-full px-4 py-2 text-left text-sm hover:bg-gray-100 transition-colors"
                >
                  Download image
                </button>
                <button
                  onClick={handleCopy}
                  className="w-full px-4 py-2 text-left text-sm hover:bg-gray-100 transition-colors"
                >
                  Copy to clipboard
                </button>
                <button
                  onClick={handleShare}
                  className="w-full px-4 py-2 text-left text-sm hover:bg-gray-100 transition-colors"
                >
                  Share via apps
                </button>
              </div>
            )}
          </div>

          <div className="relative" ref={profileRef}>
            <div
              onClick={() => setProfileOpen(!profileOpen)}
              className="flex items-center gap-2 cursor-pointer group"
            >
              <div className="relative w-10 h-10 rounded-full overflow-hidden border border-gray-200">
                <Image
                  src={userImage}
                  alt="Profile"
                  fill
                  className="object-cover"
                />
              </div>
              <span className="text-gray-500 group-hover:text-black transition-colors">
                ▾
              </span>
            </div>
            {profileOpen && (
              <div className="absolute right-0 mt-3 w-44 bg-white border border-gray-200 rounded-lg shadow-lg overflow-hidden animate-in fade-in zoom-in-95 duration-200">
                <button
                  onClick={() => router.push("/settings")}
                  className="w-full px-4 py-2 text-left text-sm hover:bg-gray-100 transition-colors"
                >
                  Settings
                </button>
                <button
                  onClick={() => {
                    localStorage.removeItem("token");
                    router.push("/login");
                  }}
                  className="w-full px-4 py-2 text-left text-sm text-red-600 hover:bg-gray-100 transition-colors"
                >
                  Logout
                </button>
              </div>
            )}
          </div>
        </div>
      </div>
    </header>
  );
};

export default Header;
