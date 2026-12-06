import type { Metadata } from "next";

export const metadata: Metadata = { title: "Maç analizi" };

export default function Layout({ children }: { children: React.ReactNode }) {
  return children;
}
