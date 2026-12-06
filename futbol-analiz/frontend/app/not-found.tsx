import Link from "next/link";

export default function NotFound() {
  return (
    <div className="mx-auto max-w-md py-16 text-center">
      <h1 className="text-xl font-semibold text-ink">Sayfa bulunamadı</h1>
      <p className="mt-2 text-sm text-ink-2">Aradığınız sayfa yok ya da taşınmış olabilir.</p>
      <Link href="/" className="mt-6 inline-block rounded-lg border border-line-strong px-4 py-2 text-sm text-ink hover:bg-surface-2">
        Maçlara dön
      </Link>
    </div>
  );
}
