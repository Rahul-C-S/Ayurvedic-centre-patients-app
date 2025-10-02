import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart';
import 'package:ayurvedic_centre_patients_app/core/utils/log.dart';

class PdfService {
  // Exact color palette from design
  static final darkGreen = PdfColor.fromHex('#006837');
  static final lightGreen = PdfColor.fromHex('#8CC63F');
  static final darkGray = PdfColor.fromHex('#737373');
  static final lightGray = PdfColor.fromHex('#9A9A9A');
  static final dividerColor = PdfColor.fromHex('#CBCBCB');

  // Layout constants
  static const double pageWidth = 595.0;
  static const double pageHeight = 842.0;
  static const double leftMargin = 48.0;
  static const double rightMargin = 49.0;
  static const double contentWidth = 498.0;

  Future<File?> generateBookingReceipt({
    required String patientName,
    required String phone,
    required String address,
    required String treatmentDate,
    required String treatmentTime,
    required String branchName,
    required List<Map<String, dynamic>> treatments,
    required String payment,
    required String totalAmount,
    required String discountAmount,
    required String advanceAmount,
    required String balanceAmount,
  }) async {
    try {
      final pdf = pw.Document();

      // Load assets
      final logoImage = await _loadImage('assets/logo.png');
      final watermarkImage = await _loadImage('assets/watermark.png');
      final signatureImage = await _loadImage('assets/signature.png');
      final font = await _loadFont('assets/fonts/Roboto-Regular.ttf');
      final fontBold = await _loadFont('assets/fonts/Roboto-Bold.ttf');

      pdf.addPage(
        pw.Page(
          pageFormat: const PdfPageFormat(pageWidth, pageHeight),
          margin: pw.EdgeInsets.zero,
          build: (pw.Context context) {
            return pw.Stack(
              children: [
                // Watermark in background
                if (watermarkImage != null)
                  pw.Positioned.fill(
                    child: pw.Center(
                      child: pw.Opacity(
                        opacity: 0.08,
                        child: pw.Image(watermarkImage, width: 400, height: 400),
                      ),
                    ),
                  ),

                // Main content
                pw.Positioned(
                  left: leftMargin,
                  top: 40,
                  right: rightMargin,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    mainAxisSize: pw.MainAxisSize.min,
                    children: [
                      // Header Section
                      _buildHeader(logoImage, branchName, font, fontBold),
                      pw.SizedBox(height: 20),

                      // Solid Divider Line (after header)
                      _buildSolidLine(),
                      pw.SizedBox(height: 20),

                      // Patient Details Section
                      _buildPatientSection(
                        patientName,
                        address,
                        phone,
                        treatmentDate,
                        treatmentTime,
                        font,
                        fontBold,
                      ),
                      pw.SizedBox(height: 20),

                      // Divider Line
                      _buildDashedLine(),
                      pw.SizedBox(height: 20),

                      // Treatments Section
                      _buildTreatmentsSection(treatments, font, fontBold),
                      pw.SizedBox(height: 20),

                      // Divider Line
                      _buildDashedLine(),
                      pw.SizedBox(height: 20),

                      // Payment Summary & Signature
                      _buildPaymentSection(
                        totalAmount,
                        discountAmount,
                        advanceAmount,
                        balanceAmount,
                        signatureImage,
                        font,
                        fontBold,
                      ),
                      pw.SizedBox(height: 40),

                      // Divider Line
                      _buildDashedLine(),
                      pw.SizedBox(height: 10),

                      // Footer
                      _buildFooter(font),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      );

      // Save PDF
      final output = await getApplicationDocumentsDirectory();
      final file = File(
          '${output.path}/booking_receipt_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await file.writeAsBytes(await pdf.save());

      Log.info('PDF generated successfully: ${file.path}');
      return file;
    } catch (e, s) {
      Log.error('Error generating PDF', e, s);
      return null;
    }
  }

  Future<pw.ImageProvider?> _loadImage(String assetPath) async {
    try {
      final byteData = await rootBundle.load(assetPath);
      return pw.MemoryImage(byteData.buffer.asUint8List());
    } catch (e) {
      Log.error('Error loading image: $assetPath', e);
      return null;
    }
  }

  Future<pw.Font> _loadFont(String assetPath) async {
    final byteData = await rootBundle.load(assetPath);
    return pw.Font.ttf(byteData);
  }

  /// Header Section: Logo on left, Location/Address/Contact on right
  pw.Widget _buildHeader(
    pw.ImageProvider? logo,
    String branchName,
    pw.Font font,
    pw.Font fontBold,
  ) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Logo on left
        if (logo != null) pw.Image(logo, width: 80, height: 80),

        pw.SizedBox(width: 40),

        // Location and contact details on right
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            // Location (bold black)
            pw.Text(
              branchName.toUpperCase(),
              style: pw.TextStyle(
                font: fontBold,
                fontSize: 16,
                color: PdfColors.black,
              ),
            ),
            pw.SizedBox(height: 4),
            // Address
            pw.Text(
              'Cheepunkal P.O, Kumarakom, kottayam, Kerala - 686563',
              style: pw.TextStyle(
                font: font,
                fontSize: 9,
                color: darkGray,
              ),
            ),
            pw.SizedBox(height: 2),
            // Email
            pw.Text(
              'e-mail: unknown@gmail.com',
              style: pw.TextStyle(
                font: font,
                fontSize: 9,
                color: darkGray,
              ),
            ),
            pw.SizedBox(height: 2),
            // Phone
            pw.Text(
              'Mob: +91 9876543210 | +91 9876543210',
              style: pw.TextStyle(
                font: font,
                fontSize: 9,
                color: darkGray,
              ),
            ),
            pw.SizedBox(height: 2),
            // GST
            pw.Text(
              'GST No: 32AABCU9603R1ZW',
              style: pw.TextStyle(
                font: font,
                fontSize: 9,
                color: darkGray,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Solid divider line
  pw.Widget _buildSolidLine() {
    return pw.Container(
      width: contentWidth,
      height: 1,
      color: dividerColor,
    );
  }

  /// Dashed divider line
  pw.Widget _buildDashedLine() {
    return pw.Container(
      width: contentWidth,
      height: 1,
      decoration: pw.BoxDecoration(
        border: pw.Border(
          top: pw.BorderSide(
            color: dividerColor,
            width: 0.8,
            style: pw.BorderStyle.dashed,
          ),
        ),
      ),
    );
  }

  /// Patient Details Section
  pw.Widget _buildPatientSection(
    String name,
    String address,
    String phone,
    String treatmentDate,
    String treatmentTime,
    pw.Font font,
    pw.Font fontBold,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Patient Details',
          style: pw.TextStyle(
            font: fontBold,
            fontSize: 16,
            color: darkGreen,
          ),
        ),
        pw.SizedBox(height: 16),

        // Left side: Name, Address, WhatsApp
        // Right side: Booked On, Treatment Date, Treatment Time
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Left column
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _buildLabelValue('Name', name, font, fontBold),
                pw.SizedBox(height: 8),
                _buildLabelValue('Address', address, font, fontBold),
                pw.SizedBox(height: 8),
                _buildLabelValue('WhatsApp Number', phone, font, fontBold),
              ],
            ),

            pw.Spacer(),

            // Right column
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _buildLabelValue('Booked On', '31/01/2024 | 12:12pm', font, fontBold),
                pw.SizedBox(height: 8),
                _buildLabelValue('Treatment Date', treatmentDate, font, fontBold),
                pw.SizedBox(height: 8),
                _buildLabelValue('Treatment Time', treatmentTime, font, fontBold),
              ],
            ),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildLabelValue(
    String label,
    String value,
    pw.Font font,
    pw.Font fontBold,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            font: fontBold,
            fontSize: 10,
            color: PdfColors.black,
          ),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          value,
          style: pw.TextStyle(
            font: font,
            fontSize: 10,
            color: darkGray,
          ),
        ),
      ],
    );
  }

  /// Treatments Section - Table without borders
  pw.Widget _buildTreatmentsSection(
    List<Map<String, dynamic>> treatments,
    pw.Font font,
    pw.Font fontBold,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Table Header
        pw.Row(
          children: [
            pw.SizedBox(
              width: 180,
              child: pw.Text(
                'Treatment',
                style: pw.TextStyle(
                  font: fontBold,
                  fontSize: 12,
                  color: darkGreen,
                ),
              ),
            ),
            pw.SizedBox(
              width: 80,
              child: pw.Text(
                'Price',
                style: pw.TextStyle(
                  font: fontBold,
                  fontSize: 12,
                  color: darkGreen,
                ),
              ),
            ),
            pw.SizedBox(
              width: 60,
              child: pw.Text(
                'Male',
                style: pw.TextStyle(
                  font: fontBold,
                  fontSize: 12,
                  color: darkGreen,
                ),
              ),
            ),
            pw.SizedBox(
              width: 80,
              child: pw.Text(
                'Female',
                style: pw.TextStyle(
                  font: fontBold,
                  fontSize: 12,
                  color: darkGreen,
                ),
              ),
            ),
            pw.SizedBox(
              width: 98,
              child: pw.Text(
                'Total',
                style: pw.TextStyle(
                  font: fontBold,
                  fontSize: 12,
                  color: darkGreen,
                ),
                textAlign: pw.TextAlign.right,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 12),

        // Treatment rows
        ...treatments.map((treatment) {
          final maleCount = treatment['male'] ?? 0;
          final femaleCount = treatment['female'] ?? 0;
          final price = double.tryParse(treatment['price']?.toString() ?? '0') ?? 0;
          final itemPrice = price / (maleCount + femaleCount);

          return pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 8),
            child: pw.Row(
              children: [
                pw.SizedBox(
                  width: 180,
                  child: pw.Text(
                    treatment['name'] ?? '',
                    style: pw.TextStyle(
                      font: font,
                      fontSize: 11,
                      color: darkGray,
                    ),
                  ),
                ),
                pw.SizedBox(
                  width: 80,
                  child: pw.Text(
                    '₹${itemPrice.toInt()}',
                    style: pw.TextStyle(
                      font: font,
                      fontSize: 11,
                      color: darkGray,
                    ),
                  ),
                ),
                pw.SizedBox(
                  width: 60,
                  child: pw.Text(
                    '$maleCount',
                    style: pw.TextStyle(
                      font: font,
                      fontSize: 11,
                      color: darkGray,
                    ),
                  ),
                ),
                pw.SizedBox(
                  width: 80,
                  child: pw.Text(
                    '$femaleCount',
                    style: pw.TextStyle(
                      font: font,
                      fontSize: 11,
                      color: darkGray,
                    ),
                  ),
                ),
                pw.SizedBox(
                  width: 98,
                  child: pw.Text(
                    '₹${price.toInt()}',
                    style: pw.TextStyle(
                      font: font,
                      fontSize: 11,
                      color: darkGray,
                    ),
                    textAlign: pw.TextAlign.right,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  /// Payment Summary Section with Thank You and Signature
  pw.Widget _buildPaymentSection(
    String totalAmount,
    String discountAmount,
    String advanceAmount,
    String balanceAmount,
    pw.ImageProvider? signature,
    pw.Font font,
    pw.Font fontBold,
  ) {
    // Convert discount and advance to zero if empty
    final discount = discountAmount.trim().isEmpty ? '0' : discountAmount;
    final advance = advanceAmount.trim().isEmpty ? '0' : advanceAmount;

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        // Payment summary
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            _buildPaymentRow('Total Amount', '₹$totalAmount', font, fontBold),
            pw.SizedBox(height: 8),
            _buildPaymentRow('Discount', '₹$discount', font, fontBold),
            pw.SizedBox(height: 8),
            _buildPaymentRow('Advance', '₹$advance', font, fontBold),
            pw.SizedBox(height: 8),
            pw.Container(
              width: 200,
              height: 1,
              decoration: pw.BoxDecoration(
                border: pw.Border(
                  top: pw.BorderSide(
                    color: dividerColor,
                    width: 0.8,
                    style: pw.BorderStyle.dashed,
                  ),
                ),
              ),
            ),
            pw.SizedBox(height: 8),
            _buildPaymentRow('Balance', '₹$balanceAmount', font, fontBold, isBold: true),
          ],
        ),
        pw.SizedBox(height: 20),

        // Thank you section (right-aligned)
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(
              'Thank you for choosing us',
              style: pw.TextStyle(
                font: fontBold,
                fontSize: 14,
                color: darkGreen,
              ),
              textAlign: pw.TextAlign.right,
            ),
            pw.SizedBox(height: 6),
            pw.Container(
              width: 250,
              child: pw.Text(
                'Your well-being is our commitment, and we\'re honored\nyou\'ve entrusted us with your health journey',
                style: pw.TextStyle(
                  font: font,
                  fontSize: 9,
                  color: lightGray,
                ),
                textAlign: pw.TextAlign.right,
              ),
            ),
            pw.SizedBox(height: 16),

            // Signature
            if (signature != null)
              pw.Image(signature, width: 100, height: 50),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildPaymentRow(
    String label,
    String value,
    pw.Font font,
    pw.Font fontBold, {
    bool isBold = false,
  }) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            font: isBold ? fontBold : font,
            fontSize: isBold ? 14 : 12,
            color: isBold ? PdfColors.black : darkGray,
          ),
        ),
        pw.SizedBox(width: 40),
        pw.Text(
          value,
          style: pw.TextStyle(
            font: isBold ? fontBold : font,
            fontSize: isBold ? 14 : 12,
            color: isBold ? PdfColors.black : darkGray,
          ),
        ),
      ],
    );
  }

  /// Footer Section - Just the booking policy text
  pw.Widget _buildFooter(pw.Font font) {
    return pw.Center(
      child: pw.Text(
        '"Booking amount is non-refundable, and it\'s important to arrive on the allotted time for your treatment"',
        style: pw.TextStyle(
          font: font,
          fontSize: 8,
          color: lightGray,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  /// Opens the PDF file for viewing/sharing with print preview
  Future<void> viewPdf(File pdfFile) async {
    try {
      final bytes = await pdfFile.readAsBytes();
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => bytes,
        name: 'Booking Receipt',
        format: const PdfPageFormat(pageWidth, pageHeight),
      );
    } catch (e, s) {
      Log.error('Error viewing PDF', e, s);
    }
  }

  /// Shares the PDF file
  Future<void> sharePdf(File pdfFile) async {
    try {
      final bytes = await pdfFile.readAsBytes();
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'booking_receipt.pdf',
      );
    } catch (e, s) {
      Log.error('Error sharing PDF', e, s);
    }
  }
}
