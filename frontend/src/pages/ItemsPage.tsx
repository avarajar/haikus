import { useEffect, useState } from "react";
import {
  useAppDispatch,
  useAppSelector,
} from "../hooks/useAppDispatch";
import {
  fetchItems,
  createItem,
  updateItem,
  deleteItem,
  clearError,
} from "../store/slices/itemsSlice";
import type { Item, ItemCreate } from "../types/item";
import ItemForm from "../components/ItemForm";
import ItemRow from "../components/ItemRow";
import ConfirmDialog from "../components/ConfirmDialog";
import ErrorBanner from "../components/ErrorBanner";

export default function ItemsPage() {
  const dispatch = useAppDispatch();
  const { items, loading, error } = useAppSelector((s) => s.items);

  const [editing, setEditing] = useState<Item | null>(null);
  const [deleting, setDeleting] = useState<Item | null>(null);

  useEffect(() => {
    dispatch(fetchItems());
  }, [dispatch]);

  const handleCreate = (data: ItemCreate) => {
    dispatch(createItem(data));
  };

  const handleToggle = (item: Item) => {
    dispatch(
      updateItem({ id: item.id, payload: { completed: !item.completed } }),
    );
  };

  const handleEditSubmit = (data: ItemCreate) => {
    if (!editing) return;
    dispatch(updateItem({ id: editing.id, payload: data }));
    setEditing(null);
  };

  const handleDeleteConfirm = () => {
    if (!deleting) return;
    dispatch(deleteItem(deleting.id));
    setDeleting(null);
  };

  return (
    <section>
      <h2 className="mb-4 text-xl font-semibold">Items</h2>

      {error && (
        <ErrorBanner
          message={error}
          onDismiss={() => dispatch(clearError())}
        />
      )}

      {editing ? (
        <>
          <h3 className="mb-2 text-sm font-medium text-gray-600">
            Editing: {editing.title}
          </h3>
          <ItemForm
            initial={editing}
            onSubmit={handleEditSubmit}
            onCancel={() => setEditing(null)}
          />
        </>
      ) : (
        <ItemForm onSubmit={handleCreate} />
      )}

      {loading ? (
        <p className="py-8 text-center text-sm text-gray-500">Loading...</p>
      ) : items.length === 0 ? (
        <p className="py-8 text-center text-sm text-gray-400">
          No items yet. Create one above.
        </p>
      ) : (
        <table className="w-full text-left">
          <thead>
            <tr className="border-b-2 border-gray-200 text-xs font-medium uppercase tracking-wide text-gray-500">
              <th className="py-2 pr-3 w-8">Done</th>
              <th className="py-2 pr-3">Title</th>
              <th className="py-2 pr-3">Description</th>
              <th className="py-2 text-right">Actions</th>
            </tr>
          </thead>
          <tbody>
            {items.map((item) => (
              <ItemRow
                key={item.id}
                item={item}
                onToggle={handleToggle}
                onEdit={setEditing}
                onDelete={setDeleting}
              />
            ))}
          </tbody>
        </table>
      )}

      {deleting && (
        <ConfirmDialog
          message={`Delete "${deleting.title}"? This cannot be undone.`}
          onConfirm={handleDeleteConfirm}
          onCancel={() => setDeleting(null)}
        />
      )}
    </section>
  );
}
