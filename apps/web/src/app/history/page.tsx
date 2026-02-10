"use client";

import { useEffect, useState, Suspense } from "react";
import { useSearchParams } from "next/navigation";
import Header from "@/components/Header";
import FilterBar from "@/components/FilterBar";
import { getHistory } from "@/lib/dashboard";
import socket from "@/lib/socket";
import Image from "next/image";

function HistoryContent() {
  const [products, setProducts] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const searchParams = useSearchParams();
  const searchQuery = searchParams?.get("search") || "";

  const [productFilter, setProductFilter] = useState("All Devices");

  useEffect(() => {
    async function fetchData() {
      try {
        setLoading(true);
        setError(null);
        const data = await getHistory({
          type: productFilter,
          search: searchQuery,
        });
        if (data) {
          setProducts(data);
        }
      } catch (err) {
        console.error("History fetch error:", err);
        setError("Failed to load history");
      } finally {
        setLoading(false);
      }
    }
    fetchData();
  }, [productFilter, searchQuery]);

  useEffect(() => {
    const handleNewDetection = (newItem: any) => {
      const matchType =
        productFilter === "All Devices" ||
        newItem.product_type === productFilter;
      let matchSearch = true;
      if (searchQuery) {
        const q = searchQuery.toLowerCase();
        const text = (
          newItem.brand +
          " " +
          newItem.model_or_series +
          " " +
          newItem.product_type
        ).toLowerCase();
        matchSearch = text.includes(q);
      }

      if (matchType && matchSearch) {
        setProducts((prev) => [newItem, ...prev]);
      }
    };

    socket.on("detection:new", handleNewDetection);
    return () => {
      socket.off("detection:new", handleNewDetection);
    };
  }, [productFilter, searchQuery]);

  return (
    <div className="min-h-screen bg-white pb-12">
      <Header />
      <div className="max-w-7xl mx-auto px-6 lg:px-8 mt-4">
        <FilterBar onProductChange={setProductFilter} />
      </div>

      <div className="max-w-7xl mx-auto px-6 lg:px-8 mt-10">
        {searchQuery && (
          <div className="mb-6 text-gray-600">
            Results for{" "}
            <span className="font-semibold text-black">"{searchQuery}"</span>
            {products.length === 0 && !loading && " (No matches found)"}
          </div>
        )}

        {loading && (
          <div className="text-center text-gray-500 mt-20 animate-pulse">
            Loading history...
          </div>
        )}
        {error && <div className="text-center text-red-500 mt-20">{error}</div>}

        {!loading && !error && products.length === 0 && (
          <div className="text-center text-gray-500 mt-20">
            No detected items found.
          </div>
        )}

        {!loading && products.length > 0 && (
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-8">
            {products.map((item) => (
              <div
                key={item._id || item.id}
                className="bg-white border border-gray-100 rounded-xl shadow-sm hover:shadow-md transition-all hover:scale-[1.02] overflow-hidden group"
              >
                <div className="h-44 bg-gray-50 flex items-center justify-center relative">
                  {!item._id && (
                    <span className="absolute top-2 right-2 bg-black text-white text-[10px] px-2 py-1 rounded-full uppercase tracking-wider font-bold">
                      Catalog
                    </span>
                  )}
                  <div className="relative w-full h-full p-4">
                    <Image
                      src={item.image || "/placeholder.png"}
                      alt={`${item.brand} ${item.model_or_series}`}
                      fill
                      className="object-contain p-4 group-hover:scale-105 transition-transform"
                    />
                  </div>
                </div>

                <div className="p-4">
                  <div className="mb-3">
                    <h2 className="font-semibold text-gray-900 group-hover:blockUp transition-all">
                      {item.brand} {item.model_or_series}
                    </h2>
                    <span className="inline-block mt-1 text-xs px-2 py-0.5 rounded bg-gray-100 text-gray-600 capitalize">
                      {item.product_type}
                    </span>
                  </div>

                  <div className="mb-4">
                    {item.metals && item.metals.length > 0 && (
                      <div className="mb-2">
                        <p className="text-[11px] font-medium text-gray-700">
                          Metals
                        </p>
                        <div className="flex flex-wrap gap-1 mt-1">
                          {item.metals.map((v: string, i: number) => (
                            <span
                              key={i}
                              className="px-2 py-0.5 bg-gray-50 border border-gray-100 rounded text-[10px] text-gray-600 capitalize"
                            >
                              {v}
                            </span>
                          ))}
                        </div>
                      </div>
                    )}
                  </div>

                  <div>
                    <div className="flex justify-between text-[10px] font-medium text-gray-500 mb-1 uppercase tracking-wider">
                      <span>Confidence</span>
                      <span>
                        {item.confidence > 1
                          ? item.confidence
                          : Math.round(item.confidence * 100)}
                        %
                      </span>
                    </div>
                    <div className="h-1.5 bg-gray-100 rounded-full overflow-hidden">
                      <div
                        className={`h-full transition-all duration-1000 ${
                          (item.confidence > 1
                            ? item.confidence
                            : item.confidence * 100) >= 85
                            ? "bg-green-500"
                            : (item.confidence > 1
                                  ? item.confidence
                                  : item.confidence * 100) >= 60
                              ? "bg-yellow-500"
                              : "bg-red-500"
                        }`}
                        style={{
                          width: `${item.confidence > 1 ? item.confidence : item.confidence * 100}%`,
                        }}
                      />
                    </div>
                  </div>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}

export default function DetectionHistoryPage() {
  return (
    <Suspense
      fallback={
        <div className="min-h-screen bg-white flex items-center justify-center">
          Loading...
        </div>
      }
    >
      <HistoryContent />
    </Suspense>
  );
}
