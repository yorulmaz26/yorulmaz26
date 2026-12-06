import type { Metadata, Viewport } from "next";
import "./globals.css";
import { AppShell } from "@/components/AppShell";
import { DataProvider } from "@/components/DataProvider";
import { UpdateManager } from "@/components/UpdateManager";

export const metadata: Metadata = {
  title: {
    default: "Çift Modelli Futbol Analiz",
    template: "%s · Çift Modelli Futbol Analiz",
  },
  description:
    "İstatistiksel model (Model A) ile istatistik + tarihsel oran örüntüsü modelini (Model B) karşılaştıran futbol olasılık analizi. Olasılık tahminidir; bahis tavsiyesi değildir.",
  applicationName: "Futbol Analiz",
  robots: { index: false, follow: false },
};

export const viewport: Viewport = {
  width: "device-width",
  initialScale: 1,
  viewportFit: "cover",
  themeColor: "#0b0f14",
  colorScheme: "dark",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="tr" className="dark">
      <body>
        <DataProvider>
          <AppShell>{children}</AppShell>
          <UpdateManager />
        </DataProvider>
      </body>
    </html>
  );
}
