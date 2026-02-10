"use client";

import { useEffect, useRef, useState } from "react";

interface StatCardProps {
  title: string;
  value: string | number | undefined | null;
  subtext?: string;
}

const StatCard = ({ title, value, subtext }: StatCardProps) => {
  const [displayValue, setDisplayValue] = useState("0");
  const rafRef = useRef<number | null>(null);

  useEffect(() => {
    if (value === undefined || value === null) return;

    if (value === "--") {
      setDisplayValue("--");
      return;
    }

    const valueStr = String(value);
    const match = valueStr.match(/([\d.]+)/);
    if (!match) {
      setDisplayValue(valueStr);
      return;
    }

    const number = parseFloat(match[1]);
    const suffix = valueStr.replace(match[1], "");

    if (rafRef.current) {
      cancelAnimationFrame(rafRef.current);
    }

    const duration = 500;
    const startTime = performance.now();

    const animate = (now: number) => {
      const progress = Math.min((now - startTime) / duration, 1);
      const eased = 1 - Math.pow(1 - progress, 3);
      const current = Math.round(eased * number);

      setDisplayValue(`${current}${suffix}`);

      if (progress < 1) {
        rafRef.current = requestAnimationFrame(animate);
      } else {
        setDisplayValue(`${number}${suffix}`);
      }
    };

    rafRef.current = requestAnimationFrame(animate);

    return () => {
      if (rafRef.current) {
        cancelAnimationFrame(rafRef.current);
      }
    };
  }, [value]);

  return (
    <div className="bg-white border border-gray-200 rounded-xl p-6 shadow-sm transition-all duration-500 ease-out hover:-translate-y-1 hover:shadow-md animate-in fade-in slide-in-from-bottom-4 duration-1000">
      <p className="text-sm font-medium text-gray-900">{title}</p>
      <p className="mt-3 text-4xl font-semibold text-black tabular-nums">
        {displayValue}
      </p>
      {subtext && <p className="mt-2 text-sm text-gray-500">{subtext}</p>}
    </div>
  );
};

export default StatCard;
