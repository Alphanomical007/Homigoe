import html2canvas from 'html2canvas';
import jsPDF from 'jspdf';
import Papa from 'papaparse';

export interface ExportOptions {
  filename?: string;
  format?: 'csv' | 'pdf' | 'json';
}

/**
 * Export table data to CSV
 */
export async function exportTableToCSV<T extends Record<string, any>>(
  data: T[],
  columns: (keyof T)[],
  filename: string = 'table-export'
) {
  if (data.length === 0) {
    console.warn('No data to export');
    return;
  }

  const csvData = data.map((row) => {
    const newRow: Record<string, any> = {};
    columns.forEach((col) => {
      newRow[String(col)] = row[col];
    });
    return newRow;
  });

  const csv = Papa.unparse(csvData);
  downloadFile(csv, `${filename}.csv`, 'text/csv');
}

/**
 * Export table data to JSON
 */
export async function exportTableToJSON<T extends Record<string, any>>(
  data: T[],
  filename: string = 'table-export'
) {
  const json = JSON.stringify(data, null, 2);
  downloadFile(json, `${filename}.json`, 'application/json');
}

/**
 * Export chart as image and PDF
 */
export async function exportChartToPDF(
  elementId: string,
  filename: string = 'chart-export'
) {
  try {
    const element = document.getElementById(elementId);
    if (!element) {
      throw new Error(`Element with id "${elementId}" not found`);
    }

    const canvas = await html2canvas(element, {
      backgroundColor: '#ffffff',
      scale: 2,
    });

    const imgData = canvas.toDataURL('image/png');
    const pdf = new jsPDF('l', 'mm', 'a4');
    const imgWidth = 297;
    const imgHeight = (canvas.height * imgWidth) / canvas.width;

    pdf.addImage(imgData, 'PNG', 0, 0, imgWidth, imgHeight);
    pdf.save(`${filename}.pdf`);
  } catch (error) {
    console.error('Error exporting chart to PDF:', error);
    throw error;
  }
}

/**
 * Export chart as image
 */
export async function exportChartAsImage(
  elementId: string,
  filename: string = 'chart-export'
) {
  try {
    const element = document.getElementById(elementId);
    if (!element) {
      throw new Error(`Element with id "${elementId}" not found`);
    }

    const canvas = await html2canvas(element, {
      backgroundColor: '#ffffff',
      scale: 2,
    });

    const link = document.createElement('a');
    link.href = canvas.toDataURL('image/png');
    link.download = `${filename}.png`;
    link.click();
  } catch (error) {
    console.error('Error exporting chart as image:', error);
    throw error;
  }
}

/**
 * Export table and chart data to PDF with multiple sections
 */
export async function exportToPDF(
  sections: Array<{
    title: string;
    elementId?: string; // for charts
    data?: any[]; // for tables
    columns?: string[];
  }>,
  filename: string = 'export'
) {
  try {
    const pdf = new jsPDF('l', 'mm', 'a4');
    const pageWidth = pdf.internal.pageSize.getWidth();
    const pageHeight = pdf.internal.pageSize.getHeight();
    let yPosition = 20;

    for (let i = 0; i < sections.length; i++) {
      const section = sections[i];

      // Add title
      pdf.setFontSize(14);
      pdf.text(section.title, 15, yPosition);
      yPosition += 15;

      if (section.elementId) {
        // Export chart
        const element = document.getElementById(section.elementId);
        if (element) {
          const canvas = await html2canvas(element, {
            backgroundColor: '#ffffff',
            scale: 1,
          });

          const imgData = canvas.toDataURL('image/png');
          const imgWidth = pageWidth - 30;
          const imgHeight = (canvas.height * imgWidth) / canvas.width;

          if (yPosition + imgHeight > pageHeight - 10) {
            pdf.addPage();
            yPosition = 20;
          }

          pdf.addImage(imgData, 'PNG', 15, yPosition, imgWidth, imgHeight);
          yPosition += imgHeight + 10;
        }
      } else if (section.data && section.columns) {
        // Export table as text
        pdf.setFontSize(10);
        let tableY = yPosition;

        section.columns.forEach((col) => {
          pdf.text(col, 15, tableY);
          tableY += 5;
        });

        tableY += 5;

        section.data.slice(0, 20).forEach((row) => {
          if (tableY > pageHeight - 10) {
            pdf.addPage();
            tableY = 20;
          }

          const values = section.columns!.map((col) => String(row[col] || ''));
          pdf.text(values.join(' | '), 15, tableY);
          tableY += 5;
        });

        yPosition = tableY + 10;
      }

      // Add new page if not last section
      if (i < sections.length - 1) {
        pdf.addPage();
        yPosition = 20;
      }
    }

    pdf.save(`${filename}.pdf`);
  } catch (error) {
    console.error('Error exporting to PDF:', error);
    throw error;
  }
}

/**
 * Download file helper
 */
function downloadFile(content: string, filename: string, mimeType: string) {
  const blob = new Blob([content], { type: mimeType });
  const url = URL.createObjectURL(blob);
  const link = document.createElement('a');
  link.href = url;
  link.download = filename;
  document.body.appendChild(link);
  link.click();
  document.body.removeChild(link);
  URL.revokeObjectURL(url);
}

/**
 * Generate report from multiple data sources
 */
export async function generateReport(
  title: string,
  sections: Array<{
    sectionTitle: string;
    type: 'chart' | 'table' | 'text';
    data: any;
    columns?: string[]; // for tables
  }>,
  format: 'pdf' | 'csv' | 'json' = 'pdf'
) {
  const timestamp = new Date().toISOString().split('T')[0];
  const filename = `${title}-${timestamp}`;

  if (format === 'pdf') {
    const pdfSections = sections.map((s) => ({
      title: s.sectionTitle,
      elementId: s.type === 'chart' ? s.data : undefined,
      data: s.type === 'table' ? s.data : undefined,
      columns: s.columns,
    }));

    await exportToPDF(pdfSections, filename);
  } else if (format === 'csv' && sections[0]?.type === 'table') {
    const firstTableSection = sections.find((s) => s.type === 'table');
    if (firstTableSection && firstTableSection.columns) {
      await exportTableToCSV(firstTableSection.data, firstTableSection.columns, filename);
    }
  } else if (format === 'json') {
    const allData = sections.map((s) => ({
      title: s.sectionTitle,
      data: s.data,
    }));
    await exportTableToJSON(allData, filename);
  }
}
