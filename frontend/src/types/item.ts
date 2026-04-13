export interface Item {
  id: number;
  title: string;
  description: string;
  completed: boolean;
}

export interface ItemCreate {
  title: string;
  description?: string;
  completed?: boolean;
}

export interface ItemUpdate {
  title?: string;
  description?: string;
  completed?: boolean;
}
