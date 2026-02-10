"use client";

import { useState, useEffect } from "react";
import Header from "@/components/Header";
import Image from "next/image";
import { getUserProfile, updateUserProfile } from "@/lib/user";

export default function SettingsPage() {
  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [imageUrl, setImageUrl] = useState("/profile.jpg");
  const [file, setFile] = useState<File | null>(null);
  const [isEditing, setIsEditing] = useState(false);
  const [loading, setLoading] = useState(false);
  const [toast, setToast] = useState<{
    type: "success" | "error";
    message: string;
  } | null>(null);

  useEffect(() => {
    fetchProfile();
  }, []);

  const fetchProfile = async () => {
    try {
      const data = await getUserProfile();
      setName(data.name || "");
      setEmail(data.email || "");
      if (data.image) {
        setImageUrl(data.image);
      }
    } catch (error) {
      console.error("Failed to fetch profile", error);
    }
  };

  const handleImage = (e: React.ChangeEvent<HTMLInputElement>) => {
    if (!isEditing) return;
    const selectedFile = e.target.files?.[0];
    if (selectedFile) {
      setFile(selectedFile);
      setImageUrl(URL.createObjectURL(selectedFile));
    }
  };

  const handleSave = async () => {
    setLoading(true);
    try {
      const formData = new FormData();
      formData.append("name", name);
      formData.append("email", email);
      if (file) {
        formData.append("image", file);
      }

      const updatedUser = await updateUserProfile(formData);

      setName(updatedUser.name);
      setEmail(updatedUser.email);
      if (updatedUser.image) {
        setImageUrl(updatedUser.image);
      }

      setIsEditing(false);
      showToast("success", "Changes saved successfully");
    } catch (error) {
      console.error(error);
      showToast("error", "Failed to save changes");
    } finally {
      setLoading(false);
    }
  };

  const handleCancel = () => {
    setIsEditing(false);
    setFile(null);
    fetchProfile();
  };

  const showToast = (type: "success" | "error", message: string) => {
    setToast({ type, message });
    setTimeout(() => setToast(null), 3000);
  };

  return (
    <div className="min-h-screen bg-white animate-fadeIn">
      <Header />

      {toast && (
        <div
          className={`fixed bottom-6 left-1/2 -translate-x-1/2 px-5 py-2 rounded-lg text-sm text-white shadow-lg animate-blockUp z-50 ${
            toast.type === "success" ? "bg-black" : "bg-red-600"
          }`}
        >
          {toast.message}
        </div>
      )}

      <div className="max-w-3xl mx-auto px-6 py-10 animate-slideUp">
        <h1 className="text-2xl font-semibold text-gray-900 mb-8">
          Account Settings
        </h1>

        <div className="bg-white border border-gray-200 rounded-xl p-8 shadow-sm">
          <div className="flex items-center gap-8 mb-10">
            <div className="relative w-24 h-24">
              <Image
                src={imageUrl}
                alt="Profile"
                fill
                className="rounded-full object-cover border border-gray-100"
              />
            </div>

            <label
              className={`text-sm font-medium transition-colors ${
                isEditing
                  ? "cursor-pointer text-black hover:text-gray-600"
                  : "cursor-not-allowed text-gray-300"
              }`}
            >
              Change photo
              <input
                type="file"
                hidden
                disabled={!isEditing}
                onChange={handleImage}
                accept="image/*"
              />
            </label>
          </div>

          <div className="space-y-6">
            <div>
              <label className="block text-xs font-bold text-gray-500 uppercase tracking-wider mb-2">
                Full name
              </label>
              <input
                value={name}
                disabled={!isEditing}
                onChange={(e) => setName(e.target.value)}
                className={`w-full px-4 py-3 rounded-lg border transition-all outline-none ${
                  isEditing
                    ? "border-gray-300 focus:border-black"
                    : "border-gray-100 bg-gray-50 text-gray-500"
                }`}
              />
            </div>

            <div>
              <label className="block text-xs font-bold text-gray-500 uppercase tracking-wider mb-2">
                Email
              </label>
              <input
                value={email}
                disabled={!isEditing}
                onChange={(e) => setEmail(e.target.value)}
                className={`w-full px-4 py-3 rounded-lg border transition-all outline-none ${
                  isEditing
                    ? "border-gray-300 focus:border-black"
                    : "border-gray-100 bg-gray-50 text-gray-500"
                }`}
              />
            </div>
          </div>

          <div className="flex gap-4 mt-10">
            {!isEditing ? (
              <button
                onClick={() => setIsEditing(true)}
                className="px-8 py-2.5 bg-black text-white rounded-lg hover:bg-gray-800 active:scale-95 transition-all text-sm font-medium"
              >
                Edit Profile
              </button>
            ) : (
              <>
                <button
                  onClick={handleSave}
                  disabled={loading}
                  className="px-8 py-2.5 bg-black text-white rounded-lg hover:bg-gray-800 active:scale-95 transition-all text-sm font-medium disabled:opacity-50"
                >
                  {loading ? "Saving..." : "Save changes"}
                </button>
                <button
                  onClick={handleCancel}
                  disabled={loading}
                  className="px-8 py-2.5 border border-gray-300 rounded-lg hover:bg-gray-50 active:scale-95 transition-all text-sm font-medium disabled:opacity-50"
                >
                  Cancel
                </button>
              </>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}
