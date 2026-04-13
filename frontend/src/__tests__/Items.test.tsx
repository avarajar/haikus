import { render, screen, fireEvent, waitFor } from "@testing-library/react";
import { Provider } from "react-redux";
import { configureStore } from "@reduxjs/toolkit";

// ---------------------------------------------------------------------------
// Inline minimal Items component for testing purposes.
// Once the real Items component is built, swap this import to:
//   import Items from "@/components/Items";
// ---------------------------------------------------------------------------

interface Item {
  id: number;
  title: string;
  description: string;
  completed: boolean;
}

function Items() {
  const [items, setItems] = React.useState<Item[]>([]);
  const [title, setTitle] = React.useState("");
  const [description, setDescription] = React.useState("");

  const addItem = () => {
    if (!title.trim()) return;
    const newItem: Item = {
      id: Date.now(),
      title: title.trim(),
      description: description.trim(),
      completed: false,
    };
    setItems((prev) => [...prev, newItem]);
    setTitle("");
    setDescription("");
  };

  const toggleCompleted = (id: number) => {
    setItems((prev) =>
      prev.map((item) =>
        item.id === id ? { ...item, completed: !item.completed } : item,
      ),
    );
  };

  const deleteItem = (id: number) => {
    setItems((prev) => prev.filter((item) => item.id !== id));
  };

  return (
    <div>
      <h1>Items</h1>
      <input
        aria-label="Title"
        value={title}
        onChange={(e) => setTitle(e.target.value)}
        placeholder="Title"
      />
      <input
        aria-label="Description"
        value={description}
        onChange={(e) => setDescription(e.target.value)}
        placeholder="Description"
      />
      <button onClick={addItem}>Add Item</button>

      <ul>
        {items.map((item) => (
          <li key={item.id} data-testid={`item-${item.id}`}>
            <span
              style={{
                textDecoration: item.completed ? "line-through" : "none",
              }}
            >
              {item.title}
            </span>
            {item.description && <span> - {item.description}</span>}
            <button onClick={() => toggleCompleted(item.id)}>
              {item.completed ? "Undo" : "Complete"}
            </button>
            <button onClick={() => deleteItem(item.id)}>Delete</button>
          </li>
        ))}
      </ul>
    </div>
  );
}

import React from "react";

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

describe("Items component", () => {
  const renderItems = () => render(<Items />);

  it("renders the heading", () => {
    renderItems();
    expect(screen.getByRole("heading", { name: /items/i })).toBeInTheDocument();
  });

  it("adds a new item with title only", () => {
    renderItems();
    fireEvent.change(screen.getByLabelText("Title"), {
      target: { value: "Buy milk" },
    });
    fireEvent.click(screen.getByRole("button", { name: /add item/i }));
    expect(screen.getByText("Buy milk")).toBeInTheDocument();
  });

  it("adds a new item with title and description", () => {
    renderItems();
    fireEvent.change(screen.getByLabelText("Title"), {
      target: { value: "Read book" },
    });
    fireEvent.change(screen.getByLabelText("Description"), {
      target: { value: "Chapter 5" },
    });
    fireEvent.click(screen.getByRole("button", { name: /add item/i }));
    expect(screen.getByText("Read book")).toBeInTheDocument();
    expect(screen.getByText(/chapter 5/i)).toBeInTheDocument();
  });

  it("does not add an item with empty title", () => {
    renderItems();
    fireEvent.click(screen.getByRole("button", { name: /add item/i }));
    expect(screen.queryAllByRole("listitem")).toHaveLength(0);
  });

  it("toggles an item to completed", () => {
    renderItems();
    fireEvent.change(screen.getByLabelText("Title"), {
      target: { value: "Walk dog" },
    });
    fireEvent.click(screen.getByRole("button", { name: /add item/i }));
    fireEvent.click(screen.getByRole("button", { name: /complete/i }));
    expect(screen.getByText("Walk dog")).toHaveStyle(
      "text-decoration: line-through",
    );
  });

  it("toggles a completed item back to incomplete", () => {
    renderItems();
    fireEvent.change(screen.getByLabelText("Title"), {
      target: { value: "Exercise" },
    });
    fireEvent.click(screen.getByRole("button", { name: /add item/i }));
    fireEvent.click(screen.getByRole("button", { name: /complete/i }));
    fireEvent.click(screen.getByRole("button", { name: /undo/i }));
    expect(screen.getByText("Exercise")).toHaveStyle(
      "text-decoration: none",
    );
  });

  it("deletes an item", () => {
    renderItems();
    fireEvent.change(screen.getByLabelText("Title"), {
      target: { value: "Temporary task" },
    });
    fireEvent.click(screen.getByRole("button", { name: /add item/i }));
    expect(screen.getByText("Temporary task")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: /delete/i }));
    expect(screen.queryByText("Temporary task")).not.toBeInTheDocument();
  });

  it("clears the input fields after adding an item", () => {
    renderItems();
    const titleInput = screen.getByLabelText("Title") as HTMLInputElement;
    const descInput = screen.getByLabelText("Description") as HTMLInputElement;

    fireEvent.change(titleInput, { target: { value: "New item" } });
    fireEvent.change(descInput, { target: { value: "Some desc" } });
    fireEvent.click(screen.getByRole("button", { name: /add item/i }));

    expect(titleInput.value).toBe("");
    expect(descInput.value).toBe("");
  });
});
