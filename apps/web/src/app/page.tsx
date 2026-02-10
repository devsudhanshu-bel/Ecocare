"use client";

import { useEffect, useState, useCallback } from "react";
import Header from "@/components/Header";
import FilterBar from "@/components/FilterBar";
import StatCard from "@/components/StatCard";
import DetectionChart from "@/components/DetectionChart";
import AlertsBox from "@/components/AlertsBox";
import RecentItemsTable from "@/components/RecentItemsTable";
import TopMaterialsChart from "@/components/TopMaterialsChart";
import socket, { connectSocket } from "@/lib/socket";
import api from "@/lib/api";

export default function DashboardPage() {
  const [stats, setStats] = useState<any>(null);
  const [loading, setLoading] = useState(true);
  const [timeRange, setTimeRange] = useState("today");

  useEffect(() => {
    connectSocket();
    return () => {
      socket.off();
    };
  }, []);

  const fetchStats = useCallback(async () => {
    try {
      setLoading(true);
      const { data } = await api.get(`/dashboard/stats?range=${timeRange}`);
      setStats(data);
    } catch (err) {
      console.error("STATS FETCH ERROR:", err);
    } finally {
      setLoading(false);
    }
  }, [timeRange]);

  useEffect(() => {
    fetchStats();
  }, [fetchStats]);

  useEffect(() => {
    const handleLiveUpdate = () => {
      fetchStats();
    };
    socket.on("detection:new", handleLiveUpdate);
    return () => {
      socket.off("detection:new", handleLiveUpdate);
    };
  }, [fetchStats]);

  return (
    <div className="min-h-screen bg-white pb-12">
      <div className="max-w-7xl mx-auto px-6 lg:px-8">
        <Header />

        <div className="mt-4">
          <FilterBar onTimeChange={setTimeRange} />
        </div>

        <div className="mt-8 grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
          {loading || !stats ? (
            <>
              <StatCard
                title="Detection Rate"
                value="--"
                subtext="Loading..."
              />
              <StatCard
                title="Total Items Analysed"
                value="--"
                subtext="Loading..."
              />
              <StatCard
                title="Error / Unknown Items"
                value="--"
                subtext="Loading..."
              />
            </>
          ) : (
            <>
              <StatCard
                title="Detection Rate"
                value={stats.detectionRate.value}
                subtext="For selected range"
              />
              <StatCard
                title="Total Items Analysed"
                value={String(stats.totalItems.value)}
                subtext="For selected range"
              />
              <StatCard
                title="Error / Unknown Items"
                value={String(stats.errorItems.value)}
                subtext="For selected range"
              />
            </>
          )}
        </div>

        <div id="dashboard-capture" className="bg-white">
          <div className="mt-8 grid grid-cols-1 lg:grid-cols-3 gap-6">
            <div className="lg:col-span-2 h-[380px]">
              <DetectionChart range={timeRange} />
            </div>
            <div className="h-[380px]">
              <AlertsBox range={timeRange} />
            </div>
          </div>

          <div className="mt-8 grid grid-cols-1 lg:grid-cols-2 gap-6">
            <div className="h-[360px] overflow-hidden">
              <RecentItemsTable range={timeRange} />
            </div>
            <div className="h-[360px] overflow-hidden">
              <TopMaterialsChart range={timeRange} />
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
