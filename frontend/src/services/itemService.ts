import api from "./api";
import type { Item, ItemCreate, ItemUpdate } from "../types/item";

const BASE = "/api/items";

export const itemService = {
  async list(): Promise<Item[]> {
    const { data } = await api.get<Item[]>(`${BASE}/`);
    return data;
  },

  async get(id: number): Promise<Item> {
    const { data } = await api.get<Item>(`${BASE}/${id}/`);
    return data;
  },

  async create(payload: ItemCreate): Promise<Item> {
    const { data } = await api.post<Item>(`${BASE}/`, payload);
    return data;
  },

  async update(id: number, payload: ItemUpdate): Promise<Item> {
    const { data } = await api.patch<Item>(`${BASE}/${id}/`, payload);
    return data;
  },

  async remove(id: number): Promise<void> {
    await api.delete(`${BASE}/${id}/`);
  },
};
