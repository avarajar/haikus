import { createSlice, createAsyncThunk } from "@reduxjs/toolkit";
import { itemService } from "../../services/itemService";
import type { Item, ItemCreate, ItemUpdate } from "../../types/item";

interface ItemsState {
  items: Item[];
  loading: boolean;
  error: string | null;
}

const initialState: ItemsState = {
  items: [],
  loading: false,
  error: null,
};

export const fetchItems = createAsyncThunk("items/fetchAll", async () => {
  return await itemService.list();
});

export const createItem = createAsyncThunk(
  "items/create",
  async (payload: ItemCreate) => {
    return await itemService.create(payload);
  },
);

export const updateItem = createAsyncThunk(
  "items/update",
  async ({ id, payload }: { id: number; payload: ItemUpdate }) => {
    return await itemService.update(id, payload);
  },
);

export const deleteItem = createAsyncThunk(
  "items/delete",
  async (id: number) => {
    await itemService.remove(id);
    return id;
  },
);

const itemsSlice = createSlice({
  name: "items",
  initialState,
  reducers: {
    clearError(state) {
      state.error = null;
    },
  },
  extraReducers: (builder) => {
    // Fetch
    builder.addCase(fetchItems.pending, (state) => {
      state.loading = true;
      state.error = null;
    });
    builder.addCase(fetchItems.fulfilled, (state, action) => {
      state.loading = false;
      state.items = action.payload;
    });
    builder.addCase(fetchItems.rejected, (state, action) => {
      state.loading = false;
      state.error = action.error.message ?? "Failed to fetch items";
    });

    // Create
    builder.addCase(createItem.fulfilled, (state, action) => {
      state.items.push(action.payload);
    });
    builder.addCase(createItem.rejected, (state, action) => {
      state.error = action.error.message ?? "Failed to create item";
    });

    // Update
    builder.addCase(updateItem.fulfilled, (state, action) => {
      const idx = state.items.findIndex((i) => i.id === action.payload.id);
      if (idx !== -1) state.items[idx] = action.payload;
    });
    builder.addCase(updateItem.rejected, (state, action) => {
      state.error = action.error.message ?? "Failed to update item";
    });

    // Delete
    builder.addCase(deleteItem.fulfilled, (state, action) => {
      state.items = state.items.filter((i) => i.id !== action.payload);
    });
    builder.addCase(deleteItem.rejected, (state, action) => {
      state.error = action.error.message ?? "Failed to delete item";
    });
  },
});

export const { clearError } = itemsSlice.actions;
export default itemsSlice.reducer;
