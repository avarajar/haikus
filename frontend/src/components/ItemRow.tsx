import type { Item } from "../types/item";

interface Props {
  item: Item;
  onToggle: (item: Item) => void;
  onEdit: (item: Item) => void;
  onDelete: (item: Item) => void;
}

export default function ItemRow({ item, onToggle, onEdit, onDelete }: Props) {
  return (
    <tr className="border-b border-gray-200 last:border-b-0">
      <td className="py-3 pr-3">
        <input
          type="checkbox"
          checked={item.completed}
          onChange={() => onToggle(item)}
          className="h-4 w-4 rounded border-gray-300 text-indigo-600 focus:ring-indigo-500"
        />
      </td>
      <td
        className={`py-3 pr-3 text-sm font-medium ${
          item.completed ? "text-gray-400 line-through" : "text-gray-900"
        }`}
      >
        {item.title}
      </td>
      <td
        className={`py-3 pr-3 text-sm ${
          item.completed ? "text-gray-300 line-through" : "text-gray-500"
        }`}
      >
        {item.description || "—"}
      </td>
      <td className="py-3 text-right text-sm">
        <button
          onClick={() => onEdit(item)}
          className="mr-3 font-medium text-indigo-600 hover:text-indigo-800"
        >
          Edit
        </button>
        <button
          onClick={() => onDelete(item)}
          className="font-medium text-red-600 hover:text-red-800"
        >
          Delete
        </button>
      </td>
    </tr>
  );
}
