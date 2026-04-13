import { http, HttpResponse } from "msw";

export interface Item {
  id: number;
  title: string;
  description: string;
  completed: boolean;
}

let nextId = 1;
let items: Item[] = [];

export function resetItems() {
  nextId = 1;
  items = [];
}

const BASE = "/api/items";

export const handlers = [
  // List items
  http.get(BASE + "/", () => {
    return HttpResponse.json({
      count: items.length,
      next: null,
      previous: null,
      results: items,
    });
  }),

  // Create item
  http.post(BASE + "/", async ({ request }) => {
    const body = (await request.json()) as Partial<Item>;
    if (!body.title) {
      return HttpResponse.json(
        { title: ["This field is required."] },
        { status: 400 },
      );
    }
    const item: Item = {
      id: nextId++,
      title: body.title,
      description: body.description ?? "",
      completed: body.completed ?? false,
    };
    items.push(item);
    return HttpResponse.json(item, { status: 201 });
  }),

  // Retrieve item
  http.get(BASE + "/:id/", ({ params }) => {
    const item = items.find((i) => i.id === Number(params.id));
    if (!item) return HttpResponse.json({ detail: "Not found." }, { status: 404 });
    return HttpResponse.json(item);
  }),

  // Update item (partial)
  http.patch(BASE + "/:id/", async ({ params, request }) => {
    const idx = items.findIndex((i) => i.id === Number(params.id));
    if (idx === -1)
      return HttpResponse.json({ detail: "Not found." }, { status: 404 });
    const body = (await request.json()) as Partial<Item>;
    items[idx] = { ...items[idx], ...body };
    return HttpResponse.json(items[idx]);
  }),

  // Delete item
  http.delete(BASE + "/:id/", ({ params }) => {
    const idx = items.findIndex((i) => i.id === Number(params.id));
    if (idx === -1)
      return HttpResponse.json({ detail: "Not found." }, { status: 404 });
    items.splice(idx, 1);
    return new HttpResponse(null, { status: 204 });
  }),

  // Health check
  http.get("/health", () => {
    return HttpResponse.json({ status: "ok", database: "ok", cache: "ok" });
  }),
];
