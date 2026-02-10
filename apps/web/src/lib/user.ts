import api from "./api";

export const getUserProfile = async () => {
  const { data } = await api.get("/user/profile");
  return data;
};

export const updateUserProfile = async (formData: FormData) => {
  const { data } = await api.put("/user/profile", formData, {
    headers: {
      "Content-Type": "multipart/form-data",
    },
  });
  return data;
};
