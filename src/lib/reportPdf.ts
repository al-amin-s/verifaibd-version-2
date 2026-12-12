import type { ReceiptRow } from "@/components/report/ReportView";
export async function reportPdf(
  receipt: ReceiptRow,
  rep: NonNullable<ReceiptRow["report"]>,
  label: string,
  summary: [string, string][],
  url: string,
) {
  const { jsPDF } = await import("jspdf");
  const doc = new jsPDF();
  let y = 18;
  const line = (s: string, size = 11) => {
    doc.setFontSize(size);
    for (const l of doc.splitTextToSize(s, 180)) {
      doc.text(l, 15, y);
      y += size * 0.5 + 1;
    }
  };
  line("VerifAI forensic report", 18);
  y += 2;
  line(`Report ID: ${receipt.id}`);
  line(`Created: ${receipt.created_at}`);
  line(`Verdict: ${label}  ·  Fake probability ${(rep.score * 100).toFixed(1)}%`, 13);
  line("Automated estimate, not proof.");
  y += 2;
  summary.forEach(([k, val]) => line(`${k}: ${val}`));
  if (rep.signals)
    Object.entries(rep.signals).forEach(([k, val]) =>
      line(`Signal ${k}: ${((val ?? 0) * 100).toFixed(1)}%`),
    );
  if (rep.explanation?.en) {
    y += 2;
    line("Explanation", 13);
    line(rep.explanation.en);
  }
  y += 2;
  line("Authenticity receipt (Ed25519, tamper-evident signature, not a blockchain)", 12);
  line(`SHA-256: ${receipt.media_sha256}`, 9);
  line(`Key: ${receipt.key_id}`, 9);
  line(`Signature: ${receipt.signature}`, 9);
  line(`Verify: ${url}`, 9);
  y += 2;
  line(
    "Limitations: limited generalization to unseen deepfake methods; not adversarially robust.",
    9,
  );
  return doc.output("blob");
}
