interface Props {
  message: string;
  onDismiss: () => void;
}

export default function ErrorBanner({ message, onDismiss }: Props) {
  return (
    <div className="mb-4 flex items-center justify-between rounded-md border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700">
      <span>{message}</span>
      <button
        onClick={onDismiss}
        className="ml-4 font-medium text-red-700 hover:text-red-900"
      >
        Dismiss
      </button>
    </div>
  );
}
