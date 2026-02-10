"use client";

import { useState, useRef, useEffect } from "react";
import { useRouter, usePathname } from "next/navigation";

interface FilterBarProps {
  onTimeChange?: (val: string) => void;
  onProductChange?: (val: string) => void;
}

const FilterBar = ({ onTimeChange, onProductChange }: FilterBarProps) => {
  const router = useRouter();
  const pathname = usePathname();
  const isHistoryPage = pathname === "/history";

  /* ================= TIME FILTER ================= */
  const timeOptions = ["Today", "Month", "Year", "Lifetime"];
  const [timeFilter, setTimeFilter] = useState("Today");
  const timeBtnRefs = useRef<(HTMLButtonElement | null)[]>([]);
  const [timeStyle, setTimeStyle] = useState<any>({});

  /* ================= HISTORY FILTER ================= */
  const productOptions = [
    "All Devices",
    "Laptop",
    "Smartphone",
    "Tablet",
    "Smartwatch",
    "Earbuds",
    "Keyboard",
    "Mouse",
  ];
  const [productFilter, setProductFilter] = useState("All Devices");
  const [open, setOpen] = useState(false);

  /* ================= MODE FILTER ================= */
  const modeOptions = ["General", "History"];
  const [mode, setMode] = useState(
    pathname === "/history" ? "History" : "General",
  );
  const modeBtnRefs = useRef<(HTMLButtonElement | null)[]>([]);
  const [modeStyle, setModeStyle] = useState<any>({});

  const updateIndicator = (
    refs: React.MutableRefObject<(HTMLButtonElement | null)[]>,
    value: string,
    options: string[],
    setter: (style: any) => void,
  ) => {
    const index = options.indexOf(value);
    const btn = refs.current[index];
    if (!btn) return;

    setter({
      width: btn.offsetWidth,
      height: btn.offsetHeight,
      left: btn.offsetLeft,
      top: btn.offsetTop,
    });
  };

  useEffect(() => {
    if (!isHistoryPage) {
      updateIndicator(timeBtnRefs, timeFilter, timeOptions, setTimeStyle);
    }
  }, [timeFilter, isHistoryPage]);

  useEffect(() => {
    updateIndicator(modeBtnRefs, mode, modeOptions, setModeStyle);
  }, [mode]);

  useEffect(() => {
    setMode(pathname === "/history" ? "History" : "General");
  }, [pathname]);

  const handleTimeChange = (option: string) => {
    setTimeFilter(option);
    onTimeChange?.(option.toLowerCase());
  };

  const handleModeChange = (option: string) => {
    setMode(option);
    if (option === "General") router.push("/");
    if (option === "History") router.push("/history");
  };

  const pageTitle = isHistoryPage ? "Detection History" : "Dashboard";

  return (
    <div className="w-full h-16 flex items-center bg-white px-6 border-b border-gray-100">
      <div className="flex items-center gap-6">
        {!isHistoryPage && (
          <>
            <div className="relative flex bg-gray-100 rounded-lg p-1">
              <div
                className="absolute bg-white rounded-md shadow transition-all duration-300"
                style={timeStyle}
              />
              {timeOptions.map((option, i) => (
                <button
                  key={option}
                  ref={(el) => {
                    timeBtnRefs.current[i] = el;
                  }}
                  onClick={() => handleTimeChange(option)}
                  className={`relative z-10 px-4 py-1.5 text-sm rounded-md transition-colors ${timeFilter === option ? "text-black" : "text-gray-500 hover:text-gray-700"}`}
                >
                  {option}
                </button>
              ))}
            </div>
            <h2 className="text-lg font-bold text-gray-900 whitespace-nowrap">
              {pageTitle}
            </h2>
          </>
        )}

        {isHistoryPage && (
          <>
            <div className="relative">
              <span className="text-xs text-gray-500 block mb-1">
                Filter by
              </span>
              <button
                onClick={() => setOpen(!open)}
                className="w-[240px] flex justify-between items-center bg-gray-100 px-4 py-2 rounded-lg text-sm text-gray-800 hover:bg-gray-200 transition-colors"
              >
                {productFilter}
                <span className="text-gray-400">▾</span>
              </button>
              {open && (
                <div className="absolute z-50 mt-2 w-full bg-white border border-gray-200 rounded-lg shadow-lg overflow-hidden animate-in fade-in zoom-in-95 duration-200">
                  {productOptions.map((option) => (
                    <button
                      key={option}
                      onClick={() => {
                        setProductFilter(option);
                        onProductChange?.(option);
                        setOpen(false);
                      }}
                      className={`w-full text-left px-4 py-2 text-sm hover:bg-gray-100 transition-colors ${productFilter === option ? "font-medium text-black" : "text-gray-600"}`}
                    >
                      {option}
                    </button>
                  ))}
                </div>
              )}
            </div>
            <h2 className="text-lg font-bold text-gray-900 whitespace-nowrap">
              Detection History
            </h2>
          </>
        )}
      </div>

      <div className="relative flex bg-gray-100 rounded-lg p-1 ml-auto">
        <div
          className="absolute bg-white rounded-md shadow transition-all duration-300"
          style={modeStyle}
        />
        {modeOptions.map((option, i) => (
          <button
            key={option}
            ref={(el) => {
              modeBtnRefs.current[i] = el;
            }}
            onClick={() => handleModeChange(option)}
            className={`relative z-10 px-5 py-1.5 text-sm rounded-md transition-colors ${mode === option ? "text-black" : "text-gray-500 hover:text-gray-700"}`}
          >
            {option}
          </button>
        ))}
      </div>
    </div>
  );
};

export default FilterBar;
