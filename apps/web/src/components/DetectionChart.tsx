"use client";

import { useEffect, useState, useCallback } from "react";
import socket from "@/lib/socket";
import api from "@/lib/api";
import {
  LineChart,
  Line,
  XAxis,
  YAxis,
  ResponsiveContainer,
  CartesianGrid,
  Tooltip,
} from "recharts";

interface DetectionChartProps {
  range: string;
}

const DetectionChart = ({ range }: DetectionChartProps) => {
  const [data, setData] = useState<any[]>([]);
  const [type, setType] = useState("products");
  const [loading, setLoading] = useState(true);

  const generateFullAxis = (rangeType: string) => {
    const now = new Date();
    switch (rangeType) {
      case "today":
        return Array.from({ length: 24 }, (_, i) => String(i).padStart(2, "0"));
      case "month":
        const daysInMonth = new Date(
          now.getFullYear(),
          now.getMonth() + 1,
          0,
        ).getDate();
        return Array.from({ length: daysInMonth }, (_, i) =>
          String(i + 1).padStart(2, "0"),
        );
      case "year":
        return Array.from({ length: 12 }, (_, i) =>
          String(i + 1).padStart(2, "0"),
        );
      case "lifetime":
        const currentYear = now.getFullYear();
        return Array.from({ length: 5 }, (_, i) => String(currentYear - 4 + i));
      default:
        return [];
    }
  };

  const mergeWithFullAxis = (apiData: any[], rangeType: string) => {
    const fullAxis = generateFullAxis(rangeType);
    const dataMap = new Map(apiData.map((d) => [d.day, d.value]));

    return fullAxis.map((label) => ({
      day: label,
      value: dataMap.get(label) || 0,
    }));
  };

  const fetchTimeline = useCallback(async () => {
    try {
      setLoading(true);
      const { data: result } = await api.get(
        `/dashboard/timeline?range=${range}`,
      );

      if (!result.data || !Array.isArray(result.data)) {
        setData(mergeWithFullAxis([], range));
      } else {
        setData(mergeWithFullAxis(result.data, range));
        setType(result.type);
      }
    } catch (err) {
      console.error("Timeline fetch failed:", err);
      setData(mergeWithFullAxis([], range));
    } finally {
      setLoading(false);
    }
  }, [range]);

  useEffect(() => {
    fetchTimeline();
  }, [fetchTimeline]);

  useEffect(() => {
    const handleLiveUpdate = () => {
      fetchTimeline();
    };
    socket.on("detection:new", handleLiveUpdate);
    return () => {
      socket.off("detection:new", handleLiveUpdate);
    };
  }, [fetchTimeline]);

  const getTitle = () => {
    if (type === "components") return "Components Detected Timeline";
    return "Products Detected Timeline";
  };

  return (
    <div className="bg-white border border-gray-200 rounded-xl p-6 shadow-sm h-full flex flex-col">
      <h3 className="text-sm font-medium text-gray-900 mb-6">{getTitle()}</h3>

      <div className="flex-1 min-h-[300px]">
        {loading ? (
          <div className="h-full flex items-center justify-center text-sm text-gray-400">
            Loading timeline...
          </div>
        ) : data.length === 0 ? (
          <div className="h-full flex items-center justify-center text-sm text-gray-400">
            No data available for this period
          </div>
        ) : (
          <ResponsiveContainer width="100%" height="100%">
            <LineChart data={data}>
              <CartesianGrid stroke="#f1f5f9" vertical={false} />
              <XAxis
                dataKey="day"
                tickLine={false}
                axisLine={false}
                tick={{ fill: "#6b7280", fontSize: 12 }}
              />
              <YAxis
                allowDecimals={false}
                tickLine={false}
                axisLine={false}
                tick={{ fill: "#6b7280", fontSize: 12 }}
              />
              <Tooltip />
              <Line
                type="monotone"
                dataKey="value"
                stroke="#000000"
                strokeWidth={2}
                dot={{
                  r: 4,
                  stroke: "#000000",
                  strokeWidth: 2,
                  fill: "#ffffff",
                }}
                activeDot={{
                  r: 6,
                  stroke: "#000000",
                  strokeWidth: 2,
                  fill: "#ffffff",
                }}
              />
            </LineChart>
          </ResponsiveContainer>
        )}
      </div>
    </div>
  );
};

export default DetectionChart;
