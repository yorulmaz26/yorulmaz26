import type { Metadata } from "next";

export const metadata: Metadata = { title: "Oran örüntüleri" };

export default function Layout({ children }: { children: React.ReactNode }) {
  return children;
}
