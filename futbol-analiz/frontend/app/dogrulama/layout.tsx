import type { Metadata } from "next";

export const metadata: Metadata = { title: "Geriye dönük test" };

export default function Layout({ children }: { children: React.ReactNode }) {
  return children;
}
