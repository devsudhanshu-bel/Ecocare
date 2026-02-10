import api from "./api";

export const getHistory = async (
  filters: { type?: string; search?: string } = {},
) => {
  const params = new URLSearchParams();
  if (filters.type && filters.type !== "All Devices")
    params.append("type", filters.type);
  if (filters.search) params.append("search", filters.search);

  const { data } = await api.get(`/dashboard/history?${params.toString()}`);
  return data;
};
