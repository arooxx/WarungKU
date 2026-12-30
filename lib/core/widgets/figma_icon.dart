import 'package:flutter/material.dart';

class FigmaSvgLayer {
  final String d;
  final bool filled;

  const FigmaSvgLayer.stroke(this.d) : filled = false;
  const FigmaSvgLayer.fill(this.d) : filled = true;
}

class FigmaIconData {
  final double viewBox;
  final double baseStrokeWidth;
  final List<FigmaSvgLayer> layers;

  const FigmaIconData({
    this.viewBox = 24.0,
    this.baseStrokeWidth = 2.0,
    required this.layers,
  });
}

/// Vector icon set sourced from the WarungKU Figma Design System ("04 Ikon Utama (24px Outline)" & "05/06").
class FigmaIcons {
  FigmaIcons._();

  // --- Official Design System Icons (exact Figma SVG paths) ---

  static const FigmaIconData kasir = FigmaIconData(
    viewBox: 20,
    baseStrokeWidth: 1.66667,
    layers: [
      FigmaSvgLayer.stroke(
        'M4.16667 3.33333H15.8333C16.7538 3.33333 17.5 4.07953 17.5 5V11.6667C17.5 12.5871 16.7538 13.3333 15.8333 13.3333H4.16667C3.24619 13.3333 2.5 12.5871 2.5 11.6667V5C2.5 4.07953 3.24619 3.33333 4.16667 3.33333Z',
      ),
      FigmaSvgLayer.stroke('M5.83333 16.6667H14.1667M7.5 13.3333V16.6667M12.5 13.3333V16.6667'),
    ],
  );

  static const FigmaIconData dashboard = FigmaIconData(
    viewBox: 20,
    baseStrokeWidth: 1.66667,
    layers: [
      FigmaSvgLayer.stroke(
        'M3.75 2.5H7.08333C7.77369 2.5 8.33333 3.05964 8.33333 3.75V8.75C8.33333 9.44036 7.77369 10 7.08333 10H3.75C3.05964 10 2.5 9.44036 2.5 8.75V3.75C2.5 3.05964 3.05964 2.5 3.75 2.5Z',
      ),
      FigmaSvgLayer.stroke(
        'M12.9167 2.5H16.25C16.9404 2.5 17.5 3.05964 17.5 3.75V5.41667C17.5 6.10702 16.9404 6.66667 16.25 6.66667H12.9167C12.2263 6.66667 11.6667 6.10702 11.6667 5.41667V3.75C11.6667 3.05964 12.2263 2.5 12.9167 2.5Z',
      ),
      FigmaSvgLayer.stroke(
        'M12.9167 10H16.25C16.9404 10 17.5 10.5596 17.5 11.25V16.25C17.5 16.9404 16.9404 17.5 16.25 17.5H12.9167C12.2263 17.5 11.6667 16.9404 11.6667 16.25V11.25C11.6667 10.5596 12.2263 10 12.9167 10Z',
      ),
      FigmaSvgLayer.stroke(
        'M3.75 13.3333H7.08333C7.77369 13.3333 8.33333 13.893 8.33333 14.5833V16.25C8.33333 16.9404 7.77369 17.5 7.08333 17.5H3.75C3.05964 17.5 2.5 16.9404 2.5 16.25V14.5833C2.5 13.893 3.05964 13.3333 3.75 13.3333Z',
      ),
    ],
  );

  static const FigmaIconData barang = FigmaIconData(
    viewBox: 20,
    baseStrokeWidth: 1.66667,
    layers: [
      FigmaSvgLayer.stroke(
        'M17.5 6.66667C17.4997 6.3744 17.4225 6.08734 17.2763 5.8343C17.13 5.58126 16.9198 5.37114 16.6667 5.225L10.8333 1.89167C10.58 1.74539 10.2926 1.66838 10 1.66838C9.70744 1.66838 9.42003 1.74539 9.16667 1.89167L3.33333 5.225C3.08022 5.37114 2.86998 5.58126 2.72372 5.8343C2.57745 6.08734 2.5003 6.3744 2.5 6.66667V13.3333C2.5003 13.6256 2.57745 13.9127 2.72372 14.1657C2.86998 14.4187 3.08022 14.6289 3.33333 14.775L9.16667 18.1083C9.42003 18.2546 9.70744 18.3316 10 18.3316C10.2926 18.3316 10.58 18.2546 10.8333 18.1083L16.6667 14.775C16.9198 14.6289 17.13 14.4187 17.2763 14.1657C17.4225 13.9127 17.4997 13.6256 17.5 13.3333V6.66667Z',
      ),
      FigmaSvgLayer.stroke('M2.75 5.83333L10 10M10 10L17.25 5.83333M10 10V18.3333'),
    ],
  );

  static const FigmaIconData penjualan = FigmaIconData(
    viewBox: 20,
    baseStrokeWidth: 1.66667,
    layers: [
      FigmaSvgLayer.stroke(
        'M3.33333 1.66667V18.3333L5 17.5L6.66667 18.3333L8.33333 17.5L10 18.3333L11.6667 17.5L13.3333 18.3333L15 17.5L16.6667 18.3333V1.66667L15 2.5L13.3333 1.66667L11.6667 2.5L10 1.66667L8.33333 2.5L6.66667 1.66667L5 2.5L3.33333 1.66667Z',
      ),
      FigmaSvgLayer.stroke('M6.66667 5.83333H13.3333M6.66667 9.16667H13.3333M6.66667 12.5H10.8333'),
    ],
  );

  static const FigmaIconData scan = FigmaIconData(
    viewBox: 20,
    baseStrokeWidth: 1.66667,
    layers: [
      FigmaSvgLayer.stroke(
        'M2.5 5.83333V4.16667C2.5 3.72464 2.67559 3.30072 2.98816 2.98816C3.30072 2.67559 3.72464 2.5 4.16667 2.5H5.83333M14.1667 2.5H15.8333C16.2754 2.5 16.6993 2.67559 17.0118 2.98816C17.3244 3.30072 17.5 3.72464 17.5 4.16667V5.83333M17.5 14.1667V15.8333C17.5 16.2754 17.3244 16.6993 17.0118 17.0118C16.6993 17.3244 16.2754 17.5 15.8333 17.5H14.1667M5.83333 17.5H4.16667C3.72464 17.5 3.30072 17.3244 2.98816 17.0118C2.67559 16.6993 2.5 16.2754 2.5 15.8333V14.1667M5.83333 10H14.1667',
      ),
    ],
  );

  static const FigmaIconData kamera = FigmaIconData(
    viewBox: 20,
    baseStrokeWidth: 1.66667,
    layers: [
      FigmaSvgLayer.stroke(
        'M12.0833 3.33333H7.91667L5.83333 5.83333H3.33333C2.89131 5.83333 2.46738 6.00893 2.15482 6.32149C1.84226 6.63405 1.66667 7.05797 1.66667 7.5V15C1.66667 15.442 1.84226 15.866 2.15482 16.1785C2.46738 16.4911 2.89131 16.6667 3.33333 16.6667H16.6667C17.1087 16.6667 17.5326 16.4911 17.8452 16.1785C18.1577 15.866 18.3333 15.442 18.3333 15V7.5C18.3333 7.05797 18.1577 6.63405 17.8452 6.32149C17.5326 6.00893 17.1087 5.83333 16.6667 5.83333H14.1667L12.0833 3.33333Z',
      ),
      FigmaSvgLayer.stroke(
        'M12.5 10.8333C12.5 12.214 11.3807 13.3333 10 13.3333C8.61929 13.3333 7.5 12.214 7.5 10.8333C7.5 9.45262 8.61929 8.33333 10 8.33333C11.3807 8.33333 12.5 9.45262 12.5 10.8333Z',
      ),
    ],
  );

  static const FigmaIconData galeri = FigmaIconData(
    viewBox: 20,
    baseStrokeWidth: 1.66667,
    layers: [
      FigmaSvgLayer.stroke(
        'M5 3.33333H15C16.3807 3.33333 17.5 4.45262 17.5 5.83333V14.1667C17.5 15.5474 16.3807 16.6667 15 16.6667H5C3.61929 16.6667 2.5 15.5474 2.5 14.1667V5.83333C2.5 4.45262 3.61929 3.33333 5 3.33333Z',
      ),
      FigmaSvgLayer.stroke(
        'M8.75 7.91667C8.75 8.60702 8.19036 9.16667 7.5 9.16667C6.80964 9.16667 6.25 8.60702 6.25 7.91667C6.25 7.22631 6.80964 6.66667 7.5 6.66667C8.19036 6.66667 8.75 7.22631 8.75 7.91667Z',
      ),
      FigmaSvgLayer.stroke(
        'M17.5 12.9167L13.5 9C13.386 8.8281 13.2312 8.6871 13.0494 8.58955C12.8677 8.49201 12.6646 8.44096 12.4583 8.44096C12.2521 8.44096 12.049 8.49201 11.8672 8.58955C11.6855 8.6871 11.5307 8.8281 11.4167 9L5 15.4167',
      ),
    ],
  );

  static const FigmaIconData flash = FigmaIconData(
    viewBox: 20,
    baseStrokeWidth: 1.66667,
    layers: [
      FigmaSvgLayer.stroke('M10.8333 1.66667L3.75 11.25H10L9.16667 18.3333L16.25 8.75H10L10.8333 1.66667Z'),
    ],
  );

  static const FigmaIconData cash = FigmaIconData(
    viewBox: 20,
    baseStrokeWidth: 1.66667,
    layers: [
      FigmaSvgLayer.stroke(
        'M3.33333 5H16.6667C17.5871 5 18.3333 5.74619 18.3333 6.66667V13.3333C18.3333 14.2538 17.5871 15 16.6667 15H3.33333C2.41286 15 1.66667 14.2538 1.66667 13.3333V6.66667C1.66667 5.74619 2.41286 5 3.33333 5Z',
      ),
      FigmaSvgLayer.stroke(
        'M12.0833 10C12.0833 11.1506 11.1506 12.0833 10 12.0833C8.84941 12.0833 7.91667 11.1506 7.91667 10C7.91667 8.84941 8.84941 7.91667 10 7.91667C11.1506 7.91667 12.0833 8.84941 12.0833 10Z',
      ),
    ],
  );

  static const FigmaIconData qris = FigmaIconData(
    viewBox: 20,
    baseStrokeWidth: 1.66667,
    layers: [
      FigmaSvgLayer.stroke(
        'M3.33333 2.5H5.83333C6.29357 2.5 6.66667 2.8731 6.66667 3.33333V5.83333C6.66667 6.29357 6.29357 6.66667 5.83333 6.66667H3.33333C2.8731 6.66667 2.5 6.29357 2.5 5.83333V3.33333C2.5 2.8731 2.8731 2.5 3.33333 2.5Z',
      ),
      FigmaSvgLayer.stroke(
        'M14.1667 2.5H16.6667C17.1269 2.5 17.5 2.8731 17.5 3.33333V5.83333C17.5 6.29357 17.1269 6.66667 16.6667 6.66667H14.1667C13.7064 6.66667 13.3333 6.29357 13.3333 5.83333V3.33333C13.3333 2.8731 13.7064 2.5 14.1667 2.5Z',
      ),
      FigmaSvgLayer.stroke(
        'M3.33333 13.3333H5.83333C6.29357 13.3333 6.66667 13.7064 6.66667 14.1667V16.6667C6.66667 17.1269 6.29357 17.5 5.83333 17.5H3.33333C2.8731 17.5 2.5 17.1269 2.5 16.6667V14.1667C2.5 13.7064 2.8731 13.3333 3.33333 13.3333Z',
      ),
      FigmaSvgLayer.stroke(
        'M17.5 13.3333H15C14.558 13.3333 14.134 13.5089 13.8215 13.8215C13.5089 14.134 13.3333 14.558 13.3333 15V17.5M10 5.83333V8.33333C10 8.77536 9.82441 9.19928 9.51184 9.51184C9.19928 9.82441 8.77536 10 8.33333 10H5.83333',
      ),
    ],
  );

  static const FigmaIconData offline = FigmaIconData(
    viewBox: 20,
    baseStrokeWidth: 1.66667,
    layers: [
      FigmaSvgLayer.stroke(
        'M1.66667 1.66667L18.3333 18.3333M4.83333 4.83333C3.68097 5.43725 2.76356 6.40906 2.22698 7.59428C1.69039 8.7795 1.56542 10.1101 1.87194 11.3745C2.17847 12.6389 2.89888 13.7645 3.91865 14.5724C4.93842 15.3804 6.19901 15.8242 7.5 15.8333H14.5833C14.9507 15.8311 15.3157 15.775 15.6667 15.6667M17.9167 13.75C18.1994 13.1802 18.3325 12.5479 18.3035 11.9125C18.2746 11.2772 18.0845 10.6596 17.7512 10.1179C17.4178 9.57619 16.9522 9.12818 16.398 8.816C15.8438 8.50382 15.2194 8.33773 14.5833 8.33333H13.0833C12.7619 7.27145 12.1442 6.32327 11.3029 5.60002C10.4616 4.87677 9.43143 4.40845 8.33333 4.25',
      ),
    ],
  );

  static const FigmaIconData pegawai = FigmaIconData(
    viewBox: 20,
    baseStrokeWidth: 1.66667,
    layers: [
      FigmaSvgLayer.stroke(
        'M13.3333 17.5V15.8333C13.3333 14.9493 12.9821 14.1014 12.357 13.4763C11.7319 12.8512 10.8841 12.5 10 12.5H5C4.11595 12.5 3.2681 12.8512 2.64298 13.4763C2.01786 14.1014 1.66667 14.9493 1.66667 15.8333V17.5',
      ),
      FigmaSvgLayer.stroke(
        'M10.8333 5.83333C10.8333 7.67428 9.34095 9.16667 7.5 9.16667C5.65905 9.16667 4.16667 7.67428 4.16667 5.83333C4.16667 3.99238 5.65905 2.5 7.5 2.5C9.34095 2.5 10.8333 3.99238 10.8333 5.83333Z',
      ),
      FigmaSvgLayer.stroke(
        'M18.3333 17.5V15.8333C18.3383 15.0905 18.0951 14.3673 17.6422 13.7785C17.1892 13.1897 16.5526 12.769 15.8333 12.5833',
      ),
    ],
  );

  static const FigmaIconData warung = FigmaIconData(
    viewBox: 20,
    baseStrokeWidth: 1.66667,
    layers: [
      FigmaSvgLayer.stroke(
        'M3.33333 10V16.6667C3.33333 17.1087 3.50893 17.5326 3.82149 17.8452C4.13405 18.1577 4.55797 18.3333 5 18.3333H15C15.442 18.3333 15.866 18.1577 16.1785 17.8452C16.4911 17.5326 16.6667 17.1087 16.6667 16.6667V10M1.66667 5.83333L5.33333 2.16667C5.64105 1.85264 6.06038 1.67293 6.5 1.66667H13.5C13.9396 1.67293 14.3589 1.85264 14.6667 2.16667L18.3333 5.83333H1.66667Z',
      ),
    ],
  );

  static const FigmaIconData laporan = FigmaIconData(
    viewBox: 20,
    baseStrokeWidth: 1.66667,
    layers: [
      FigmaSvgLayer.stroke('M2.5 2.5V17.5H17.5M15 14.1667V7.5M10.8333 14.1667V4.16667M6.66667 14.1667V11.6667'),
    ],
  );

  static const FigmaIconData cetak = FigmaIconData(
    viewBox: 20,
    baseStrokeWidth: 1.66667,
    layers: [
      FigmaSvgLayer.stroke(
        'M5 15H3.33333C2.89131 15 2.46738 14.8244 2.15482 14.5118C1.84226 14.1993 1.66667 13.7754 1.66667 13.3333V9.16667C1.66667 8.72464 1.84226 8.30072 2.15482 7.98816C2.46738 7.6756 2.89131 7.5 3.33333 7.5H16.6667C17.1087 7.5 17.5326 7.6756 17.8452 7.98816C18.1577 8.30072 18.3333 8.72464 18.3333 9.16667V13.3333C18.3333 13.7754 18.1577 14.1993 17.8452 14.5118C17.5326 14.8244 17.1087 15 16.6667 15H15M5 7.5V2.5H15V7.5',
      ),
      FigmaSvgLayer.stroke(
        'M5.83333 11.6667H14.1667C14.6269 11.6667 15 12.0398 15 12.5V16.6667C15 17.1269 14.6269 17.5 14.1667 17.5H5.83333C5.3731 17.5 5 17.1269 5 16.6667V12.5C5 12.0398 5.3731 11.6667 5.83333 11.6667Z',
      ),
    ],
  );

  static const FigmaIconData bagikan = FigmaIconData(
    viewBox: 20,
    baseStrokeWidth: 1.66667,
    layers: [
      FigmaSvgLayer.stroke(
        'M17.5 4.16667C17.5 5.54738 16.3807 6.66667 15 6.66667C13.6193 6.66667 12.5 5.54738 12.5 4.16667C12.5 2.78595 13.6193 1.66667 15 1.66667C16.3807 1.66667 17.5 2.78595 17.5 4.16667Z',
      ),
      FigmaSvgLayer.stroke(
        'M7.5 10C7.5 11.3807 6.38071 12.5 5 12.5C3.61929 12.5 2.5 11.3807 2.5 10C2.5 8.61929 3.61929 7.5 5 7.5C6.38071 7.5 7.5 8.61929 7.5 10Z',
      ),
      FigmaSvgLayer.stroke(
        'M17.5 15.8333C17.5 17.214 16.3807 18.3333 15 18.3333C13.6193 18.3333 12.5 17.214 12.5 15.8333C12.5 14.4526 13.6193 13.3333 15 13.3333C16.3807 13.3333 17.5 14.4526 17.5 15.8333Z',
      ),
      FigmaSvgLayer.stroke('M7.16667 11.25L12.8333 14.5833M12.8333 5.41667L7.16667 8.75'),
    ],
  );

  static const FigmaIconData menu = FigmaIconData(
    viewBox: 18,
    baseStrokeWidth: 1.5,
    layers: [
      FigmaSvgLayer.stroke(
        'M3.375 2.25H6.375C6.99632 2.25 7.5 2.75368 7.5 3.375V6.375C7.5 6.99632 6.99632 7.5 6.375 7.5H3.375C2.75368 7.5 2.25 6.99632 2.25 6.375V3.375C2.25 2.75368 2.75368 2.25 3.375 2.25Z',
      ),
      FigmaSvgLayer.stroke(
        'M11.625 2.25H14.625C15.2463 2.25 15.75 2.75368 15.75 3.375V6.375C15.75 6.99632 15.2463 7.5 14.625 7.5H11.625C11.0037 7.5 10.5 6.99632 10.5 6.375V3.375C10.5 2.75368 11.0037 2.25 11.625 2.25Z',
      ),
      FigmaSvgLayer.stroke(
        'M11.625 10.5H14.625C15.2463 10.5 15.75 11.0037 15.75 11.625V14.625C15.75 15.2463 15.2463 15.75 14.625 15.75H11.625C11.0037 15.75 10.5 15.2463 10.5 14.625V11.625C10.5 11.0037 11.0037 10.5 11.625 10.5Z',
      ),
      FigmaSvgLayer.stroke(
        'M3.375 10.5H6.375C6.99632 10.5 7.5 11.0037 7.5 11.625V14.625C7.5 15.2463 6.99632 15.75 6.375 15.75H3.375C2.75368 15.75 2.25 15.2463 2.25 14.625V11.625C2.25 11.0037 2.75368 10.5 3.375 10.5Z',
      ),
    ],
  );

  static const FigmaIconData sigCheck = FigmaIconData(
    viewBox: 28,
    baseStrokeWidth: 3.15,
    layers: [
      FigmaSvgLayer.stroke('M6.5625 14.4375L11.55 19.425L21.4375 9.1875'),
    ],
  );

  static const FigmaIconData sigClock = FigmaIconData(
    viewBox: 28,
    baseStrokeWidth: 3.15,
    layers: [
      FigmaSvgLayer.stroke('M14 5.6875V14.35L20.3 18.025'),
      FigmaSvgLayer.fill(
        'M14 16.1875C15.0148 16.1875 15.8375 15.3648 15.8375 14.35C15.8375 13.3352 15.0148 12.5125 14 12.5125C12.9852 12.5125 12.1625 13.3352 12.1625 14.35C12.1625 15.3648 12.9852 16.1875 14 16.1875Z',
      ),
    ],
  );

  // --- Companion 24px Outline Icons (identical 2px rounded-stroke Design System family) ---

  static const FigmaIconData kategori = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M9.5 3H14.5C15.05 3 15.5 3.45 15.5 4V8C15.5 8.55 15.05 9 14.5 9H9.5C8.95 9 8.5 8.55 8.5 8V4C8.5 3.45 8.95 3 9.5 3Z'),
      FigmaSvgLayer.stroke('M3 15H8C8.55 15 9 15.45 9 16V20C9 20.55 8.55 21 8 21H3C2.45 21 2 20.55 2 20V16C2 15.45 2.45 15 3 15Z'),
      FigmaSvgLayer.stroke('M16 15H21C21.55 15 22 15.45 22 16V20C22 20.55 21.55 21 21 21H16C15.45 21 15 20.55 15 20V16C15 15.45 15.45 15 16 15Z'),
      FigmaSvgLayer.stroke('M12 9V12M5.5 15V12H18.5V15'),
    ],
  );

  static const FigmaIconData palette = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke(
        'M12 2C6.5 2 2 6.5 2 12C2 17.5 6.5 22 12 22C12.926 22 13.648 21.254 13.648 20.312C13.648 19.882 13.489 19.477 13.21 19.167C12.936 18.864 12.78 18.47 12.78 18.06C12.78 17.136 13.529 16.387 14.453 16.387H16.416C19.5 16.387 22 13.887 22 10.803C22 5.936 17.523 2 12 2Z',
      ),
      FigmaSvgLayer.fill('M7.5 11.5C8.328 11.5 9 10.828 9 10C9 9.172 8.328 8.5 7.5 8.5C6.672 8.5 6 9.172 6 10C6 10.828 6.672 11.5 7.5 11.5Z'),
      FigmaSvgLayer.fill('M10.5 7.5C11.328 7.5 12 6.828 12 6C12 5.172 11.328 4.5 10.5 4.5C9.672 4.5 9 5.172 9 6C9 6.828 9.672 7.5 10.5 7.5Z'),
      FigmaSvgLayer.fill('M15.5 8.5C16.328 8.5 17 7.828 17 7C17 6.172 16.328 5.5 15.5 5.5C14.672 5.5 14 6.172 14 7C14 7.828 14.672 8.5 15.5 8.5Z'),
    ],
  );

  static const FigmaIconData person = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M19 21V19C19 17.9391 18.5786 16.9217 17.8284 16.1716C17.0783 15.4214 16.0609 15 15 15H9C7.93913 15 6.92172 15.4214 6.17157 16.1716C5.42143 16.9217 5 17.9391 5 19V21'),
      FigmaSvgLayer.stroke('M12 11C14.2091 11 16 9.20914 16 7C16 4.79086 14.2091 3 12 3C9.79086 3 8 4.79086 8 7C8 9.20914 9.79086 11 12 11Z'),
    ],
  );

  static const FigmaIconData personAdd = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M16 21V19C16 17.9391 15.5786 16.9217 14.8284 16.1716C14.0783 15.4214 13.0609 15 12 15H6C4.93913 15 3.92172 15.4214 3.17157 16.1716C2.42143 16.9217 2 17.9391 2 19V21'),
      FigmaSvgLayer.stroke('M9 11C11.2091 11 13 9.20914 13 7C13 4.79086 11.2091 3 9 3C6.79086 3 5 4.79086 5 7C5 9.20914 6.79086 11 9 11Z'),
      FigmaSvgLayer.stroke('M19 8V14M22 11H16'),
    ],
  );

  static const FigmaIconData logout = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M9 21H5C4.46957 21 3.96086 20.7893 3.58579 20.4142C3.21071 20.0391 3 19.5304 3 19V5C3 4.46957 3.21071 3.96086 3.58579 3.58579C3.96086 3.21071 4.46957 3 5 3H9'),
      FigmaSvgLayer.stroke('M16 17L21 12L16 7M21 12H9'),
    ],
  );

  static const FigmaIconData login = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M15 3H19C19.5304 3 20.0391 3.21071 20.4142 3.58579C20.7893 3.96086 21 4.46957 21 5V19C21 19.5304 20.7893 20.0391 20.4142 20.4142C20.0391 20.7893 19.5304 21 19 21H15'),
      FigmaSvgLayer.stroke('M10 17L15 12L10 7M15 12H3'),
    ],
  );

  static const FigmaIconData search = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M11 19C15.4183 19 19 15.4183 19 11C19 6.58172 15.4183 3 11 3C6.58172 3 3 6.58172 3 11C3 15.4183 6.58172 19 11 19Z'),
      FigmaSvgLayer.stroke('M21 21L16.65 16.65'),
    ],
  );

  static const FigmaIconData searchOff = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M11 19C15.4183 19 19 15.4183 19 11C19 6.58172 15.4183 3 11 3C6.58172 3 3 6.58172 3 11C3 15.4183 6.58172 19 11 19Z'),
      FigmaSvgLayer.stroke('M21 21L16.65 16.65M13.5 8.5L8.5 13.5M8.5 8.5L13.5 13.5'),
    ],
  );

  static const FigmaIconData add = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M12 5V19M5 12H19'),
    ],
  );

  static const FigmaIconData addBox = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M5 3H19C20.1046 3 21 3.89543 21 5V19C21 20.1046 20.1046 21 19 21H5C3.89543 21 3 20.1046 3 19V5C3 3.89543 3.89543 3 5 3Z'),
      FigmaSvgLayer.stroke('M12 8V16M8 12H16'),
    ],
  );

  static const FigmaIconData remove = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M5 12H19'),
    ],
  );

  static const FigmaIconData close = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M18 6L6 18M6 6L18 18'),
    ],
  );

  static const FigmaIconData check = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M20 6L9 17L4 12'),
    ],
  );

  static const FigmaIconData checkCircle = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M22 11.08V12C21.9988 14.1564 21.3005 16.2547 20.0093 17.9818C18.7182 19.709 16.9033 20.9725 14.8354 21.5839C12.7674 22.1953 10.5573 22.1219 8.53447 21.3746C6.51168 20.6273 4.78465 19.2461 3.61096 17.4371C2.43727 15.628 1.87979 13.4881 2.02168 11.3363C2.16356 9.18457 2.99721 7.13633 4.39828 5.49707C5.79935 3.85782 7.69279 2.71538 9.79619 2.24015C11.8996 1.76491 14.1003 1.98234 16.07 2.86'),
      FigmaSvgLayer.stroke('M9 11L12 14L22 4'),
    ],
  );

  static const FigmaIconData circleUnchecked = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M12 22C17.5228 22 22 17.5228 22 12C22 6.47715 17.5228 2 12 2C6.47715 2 2 6.47715 2 12C2 17.5228 6.47715 22 12 22Z'),
    ],
  );

  static const FigmaIconData delete = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M3 6H21M19 6V20C19 21 18 22 17 22H7C6 22 5 21 5 20V6M8 6V4C8 3 9 2 10 2H14C15 2 16 3 16 4V6'),
      FigmaSvgLayer.stroke('M10 11V17M14 11V17'),
    ],
  );

  static const FigmaIconData edit = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M17 3C17.2626 2.73735 17.5744 2.52901 17.9176 2.38687C18.2608 2.24473 18.6286 2.17157 19 2.17157C19.3714 2.17157 19.7392 2.24473 20.0824 2.38687C20.4256 2.52901 20.7374 2.73735 21 3C21.2626 3.26265 21.471 3.57444 21.6131 3.9176C21.7553 4.26077 21.8284 4.62856 21.8284 5C21.8284 5.37143 21.7553 5.73923 21.6131 6.08239C21.471 6.42555 21.2626 6.73735 21 7L7.5 20.5L2 22L3.5 16.5L17 3Z'),
    ],
  );

  static const FigmaIconData editNote = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M12 3H5C4.46957 3 3.96086 3.21071 3.58579 3.58579C3.21071 3.96086 3 4.46957 3 5V19C3 19.5304 3.21071 20.0391 3.58579 20.4142C3.96086 20.7893 4.46957 21 5 21H19C19.5304 21 20.0391 20.7893 20.4142 20.4142C20.7893 20.0391 21 19.5304 21 19V12'),
      FigmaSvgLayer.stroke('M18.375 2.625C18.7728 2.22717 19.3124 2.00368 19.875 2.00368C20.4376 2.00368 20.9772 2.22717 21.375 2.625C21.7728 3.02282 21.9963 3.56239 21.9963 4.125C21.9963 4.6876 21.7728 5.22717 21.375 5.625L12 15L8 16L9 12L18.375 2.625Z'),
    ],
  );

  static const FigmaIconData eye = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M2 12C2 12 5 5 12 5C19 5 22 12 22 12C22 12 19 19 12 19C5 19 2 12 2 12Z'),
      FigmaSvgLayer.stroke('M12 15C13.6569 15 15 13.6569 15 12C15 10.3431 13.6569 9 12 9C10.3431 9 9 10.3431 9 12C9 13.6569 10.3431 15 12 15Z'),
    ],
  );

  static const FigmaIconData eyeOff = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M9.88 9.88C9.3372 10.4228 9.00051 11.1589 9 11.9265C8.99949 12.6941 9.3352 13.4307 9.87726 13.9742C10.4193 14.5177 11.155 14.8554 11.9226 14.8569C12.6902 14.8584 13.4272 14.5236 13.97 13.98'),
      FigmaSvgLayer.stroke('M10.73 5.08C11.1513 5.02751 11.5754 5.00079 12 5C19 5 22 12 22 12C21.6303 12.8282 21.1489 13.6001 20.57 14.29M6.61 6.61C4.62125 7.96462 3.02987 9.82524 2 12C2 12 5 19 12 19C13.9159 19.0051 15.7908 18.4451 17.39 17.39'),
      FigmaSvgLayer.stroke('M2 2L22 22'),
    ],
  );

  static const FigmaIconData lock = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M5 11H19C20.1046 11 21 11.8954 21 13V20C21 21.1046 20.1046 22 19 22H5C3.89543 22 3 21.1046 3 20V13C3 11.8954 3.89543 11 5 11Z'),
      FigmaSvgLayer.stroke('M7 11V7C7 5.67392 7.52678 4.40215 8.46447 3.46447C9.40215 2.52678 10.6739 2 12 2C13.3261 2 14.5979 2.52678 15.5355 3.46447C16.4732 4.40215 17 5.67392 17 7V11'),
    ],
  );

  static const FigmaIconData lockReset = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M3 12C3 13.78 3.52784 15.5201 4.51677 17.0001C5.50571 18.4802 6.91131 19.6337 8.55585 20.3149C10.2004 20.9961 12.01 21.1743 13.7558 20.8271C15.5016 20.4798 17.1053 19.6226 18.364 18.364C19.6226 17.1053 20.4798 15.5016 20.8271 13.7558C21.1743 12.01 20.9961 10.2004 20.3149 8.55585C19.6337 6.91131 18.4802 5.50571 17.0001 4.51677C15.5201 3.52784 13.78 3 12 3C9.5 3 7.26 4 5.6 5.6L3 8'),
      FigmaSvgLayer.stroke('M3 3V8H8M12 7V12L15 14'),
    ],
  );

  static const FigmaIconData key = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M7.5 21C10.5376 21 13 18.5376 13 15.5C13 12.4624 10.5376 10 7.5 10C4.46243 10 2 12.4624 2 15.5C2 18.5376 4.46243 21 7.5 21Z'),
      FigmaSvgLayer.stroke('M21 2L11.4 11.6M15.5 7.5L19 11L22 8L18.5 4.5'),
    ],
  );

  static const FigmaIconData shieldCheck = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M12 22C12 22 20 18 20 12V5L12 2L4 5V12C4 18 12 22 12 22Z'),
      FigmaSvgLayer.stroke('M9 12L11 14L15 10'),
    ],
  );

  static const FigmaIconData warning = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M10.29 3.86L1.82 18C1.64536 18.3024 1.55296 18.6453 1.55199 18.9945C1.55101 19.3437 1.64149 19.6871 1.81442 19.9905C1.98736 20.2939 2.23672 20.5467 2.53771 20.7239C2.83869 20.901 3.1808 20.9962 3.53 21H20.47C20.8192 20.9962 21.1613 20.901 21.4623 20.7239C21.7633 20.5467 22.0126 20.2939 22.1856 19.9905C22.3585 19.6871 22.449 19.3437 22.448 18.9945C22.447 18.6453 22.3546 18.3024 22.18 18L13.71 3.86C13.5317 3.56611 13.2807 3.32312 12.9812 3.15449C12.6817 2.98585 12.3437 2.89725 12 2.89725C11.6563 2.89725 11.3183 2.98585 11.0188 3.15449C10.7193 3.32312 10.4683 3.56611 10.29 3.86Z'),
      FigmaSvgLayer.stroke('M12 9V13M12 17H12.01'),
    ],
  );

  static const FigmaIconData info = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M12 22C17.5228 22 22 17.5228 22 12C22 6.47715 17.5228 2 12 2C6.47715 2 2 6.47715 2 12C2 17.5228 6.47715 22 12 22Z'),
      FigmaSvgLayer.stroke('M12 16V12M12 8H12.01'),
    ],
  );

  static const FigmaIconData wallet = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M19 7V4C19 3.45 18.55 3 18 3H5C3.89543 3 3 3.89543 3 5C3 6.10457 3.89543 7 5 7H20C20.5523 7 21 7.44772 21 8V19C21 19.5523 20.5523 20 20 20H5C3.89543 20 3 19.1046 3 18V5'),
      FigmaSvgLayer.stroke('M17 14H17.01'),
    ],
  );

  static const FigmaIconData shoppingCart = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M2 3H5L7.68 14.39C7.86 15.16 8.55 15.7 9.34 15.7H18.42C19.2 15.7 19.88 15.17 20.07 14.41L21.5 7H6'),
      FigmaSvgLayer.stroke('M9 20.5C9.82843 20.5 10.5 19.8284 10.5 19C10.5 18.1716 9.82843 17.5 9 17.5C8.17157 17.5 7.5 18.1716 7.5 19C7.5 19.8284 8.17157 20.5 9 20.5Z'),
      FigmaSvgLayer.stroke('M18 20.5C18.8284 20.5 19.5 19.8284 19.5 19C19.5 18.1716 18.8284 17.5 18 17.5C17.1716 17.5 16.5 18.1716 16.5 19C16.5 19.8284 17.1716 20.5 18 20.5Z'),
    ],
  );

  static const FigmaIconData shoppingBag = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M6 2L3 6V20C3 20.5304 3.21071 21.0391 3.58579 21.4142C3.96086 21.7893 4.46957 22 5 22H19C19.5304 22 20.0391 21.7893 20.4142 21.4142C20.7893 21.0391 21 20.5304 21 20V6L18 2H6Z'),
      FigmaSvgLayer.stroke('M3 6H21M16 10C16 11.0609 15.5786 12.0783 14.8284 12.8284C14.0783 13.5786 13.0609 14 12 14C10.9391 14 9.92172 13.5786 9.17157 12.8284C8.42143 12.0783 8 11.0609 8 10'),
    ],
  );

  static const FigmaIconData cloudDone = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M6.5 19C4.01472 19 2 16.9853 2 14.5C2 12.1564 3.79151 10.2313 6.07974 10.0194C6.54781 7.17213 9.02024 5 12 5C15.3137 5 18 7.68629 18 11C18 11.0956 17.9978 11.1907 17.9933 11.2852C19.7204 11.7327 21 13.3016 21 15.1667C21 17.2838 19.2838 19 17.1667 19H6.5Z'),
      FigmaSvgLayer.stroke('M9 13.5L11 15.5L15 11.5'),
    ],
  );

  static const FigmaIconData refresh = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M3 12C3 9.61305 3.94821 7.32387 5.63604 5.63604C7.32387 3.94821 9.61305 3 12 3C14.516 3.00947 16.931 3.99122 18.74 5.74L21 8'),
      FigmaSvgLayer.stroke('M21 3V8H16M21 12C21 14.3869 20.0518 16.6761 18.364 18.364C16.6761 20.0518 14.3869 21 12 21C9.48395 20.9905 7.06897 20.0088 5.26 18.26L3 16M8 16H3V21'),
    ],
  );

  static const FigmaIconData flashOff = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M10.5 6.5L13 2L11 10H19L15.5 14.8M11.6 15.8L9 22L10.5 14H4L7.2 9.6'),
      FigmaSvgLayer.stroke('M2 2L22 22'),
    ],
  );

  static const FigmaIconData videoOff = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M10.66 6H14C15.1046 6 16 6.89543 16 8V10.34L22 7V17L17.5 14.5M16 16C15.724 17.1419 14.702 18 13.5 18H4.5C3.11929 18 2 16.8807 2 15.5V8.5C2 7.11929 3.11929 6 4.5 6H5.5'),
      FigmaSvgLayer.stroke('M2 2L22 22'),
    ],
  );

  static const FigmaIconData keyboard = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M4 4H20C21.1046 4 22 4.89543 22 6V18C22 19.1046 21.1046 20 20 20H4C2.89543 20 2 19.1046 2 18V6C2 4.89543 2.89543 4 4 4Z'),
      FigmaSvgLayer.stroke('M6 8H6.01M10 8H10.01M14 8H14.01M18 8H18.01M8 12H8.01M12 12H12.01M16 12H16.01M7 16H17'),
    ],
  );

  static const FigmaIconData arrowBack = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M19 12H5M12 19L5 12L12 5'),
    ],
  );

  static const FigmaIconData arrowForward = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M5 12H19M12 5L19 12L12 19'),
    ],
  );

  static const FigmaIconData chevronRight = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M9 18L15 12L9 6'),
    ],
  );

  static const FigmaIconData pdf = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M14 2H6C5.46957 2 4.96086 2.21071 4.58579 2.58579C4.21071 2.96086 4 3.46957 4 4V20C4 20.5304 4.21071 21.0391 4.58579 21.4142C4.96086 21.7893 5.46957 22 6 22H18C18.5304 22 19.0391 21.7893 19.4142 21.4142C19.7893 21.0391 20 20.5304 20 20V8L14 2Z'),
      FigmaSvgLayer.stroke('M14 2V8H20M12 18V12M9 15L12 18L15 15'),
    ],
  );

  static const FigmaIconData sun = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M12 16C14.2091 16 16 14.2091 16 12C16 9.79086 14.2091 8 12 8C9.79086 8 8 9.79086 8 12C8 14.2091 9.79086 16 12 16Z'),
      FigmaSvgLayer.stroke('M12 2V4M12 20V22M4.93 4.93L6.34 6.34M17.66 17.66L19.07 19.07M2 12H4M20 12H22M6.34 17.66L4.93 19.07M19.07 4.93L17.66 6.34'),
    ],
  );

  static const FigmaIconData moon = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M12 3C10.8065 4.19347 10.136 5.81217 10.136 7.5C10.136 9.18783 10.8065 10.8065 12 12C13.1935 13.1935 14.8122 13.864 16.5 13.864C18.1878 13.864 19.8065 13.1935 21 12C21 13.78 20.4722 15.5201 19.4832 17.0001C18.4943 18.4802 17.0887 19.6337 15.4442 20.3149C13.7996 20.9961 11.99 21.1743 10.2442 20.8271C8.49836 20.4798 6.89472 19.6226 5.63604 18.364C4.37737 17.1053 3.5202 15.5016 3.17294 13.7558C2.82567 12.01 3.0039 10.2004 3.68509 8.55585C4.36628 6.91131 5.51983 5.50571 6.99987 4.51677C8.47991 3.52784 10.22 3 12 3Z'),
    ],
  );

  static const FigmaIconData drink = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M6 8L8 20H16L18 8M4 8H20M12 8L14 3H17'),
    ],
  );

  static const FigmaIconData food = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M12 21C16.9706 21 21 16.9706 21 12H3C3 16.9706 7.02944 21 12 21Z'),
      FigmaSvgLayer.stroke('M7 21H17M10 12L17 4M14 12L19 6'),
    ],
  );

  static const FigmaIconData medical = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M5 6H19C20.1046 6 21 6.89543 21 8V18C21 19.1046 20.1046 20 19 20H5C3.89543 20 3 19.1046 3 18V8C3 6.89543 3.89543 6 5 6Z'),
      FigmaSvgLayer.stroke('M8 6V4C8 3.45 8.45 3 9 3H15C15.55 3 16 3.45 16 4V6M12 10V16M9 13H15'),
    ],
  );

  static const FigmaIconData download = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M21 15V19C21 19.5304 20.7893 20.0391 20.4142 20.4142C20.0391 20.7893 19.5304 21 19 21H5C4.46957 21 3.96086 20.7893 3.58579 20.4142C3.21071 20.0391 3 19.5304 3 19V15'),
      FigmaSvgLayer.stroke('M7 10L12 15L17 10M12 15V3'),
    ],
  );

  static const FigmaIconData chevronDown = FigmaIconData(
    layers: [
      FigmaSvgLayer.stroke('M6 9L12 15L18 9'),
    ],
  );
}

/// Renders a crisp vector icon from [FigmaIcons] inheriting [IconTheme] color & size.
class FigmaIcon extends StatelessWidget {
  final FigmaIconData icon;
  final double? size;
  final Color? color;
  final double? strokeWidth;
  final String? semanticLabel;

  const FigmaIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.strokeWidth,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final resolvedSize = size ?? theme.size ?? 20.0;
    final resolvedColor = color ?? theme.color ?? Theme.of(context).colorScheme.onSurface;
    final opacity = theme.opacity ?? 1.0;
    final finalColor = opacity < 1.0 ? resolvedColor.withValues(alpha: resolvedColor.a * opacity) : resolvedColor;

    Widget painted = SizedBox(
      width: resolvedSize,
      height: resolvedSize,
      child: CustomPaint(
        painter: _FigmaSvgPainter(
          icon: icon,
          color: finalColor,
          strokeWidthOverride: strokeWidth,
        ),
      ),
    );

    if (semanticLabel != null) {
      painted = Semantics(label: semanticLabel, child: painted);
    }
    return painted;
  }
}

class _FigmaSvgPainter extends CustomPainter {
  final FigmaIconData icon;
  final Color color;
  final double? strokeWidthOverride;

  static final Map<String, Path> _pathCache = {};

  _FigmaSvgPainter({
    required this.icon,
    required this.color,
    this.strokeWidthOverride,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / icon.viewBox;
    final strokeW = (strokeWidthOverride ?? icon.baseStrokeWidth) * scale;

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.save();
    canvas.scale(scale, size.height / icon.viewBox);

    for (final layer in icon.layers) {
      final path = _pathCache.putIfAbsent(layer.d, () => _parseSvgPath(layer.d));
      canvas.drawPath(path, layer.filled ? fillPaint : strokePaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FigmaSvgPainter oldDelegate) =>
      oldDelegate.icon != icon ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidthOverride != strokeWidthOverride;
}

Path _parseSvgPath(String d) {
  final path = Path();
  final tokens = RegExp(r'[a-zA-Z]|-?\d*\.?\d+(?:[eE][+-]?\d+)?')
      .allMatches(d)
      .map((m) => m.group(0)!)
      .toList();

  var i = 0;
  var cmd = '';
  var curX = 0.0;
  var curY = 0.0;
  var startX = 0.0;
  var startY = 0.0;
  var prevCtrlX = 0.0;
  var prevCtrlY = 0.0;
  var prevCmd = '';

  double nextNum() => double.parse(tokens[i++]);

  bool isNum(int idx) => idx < tokens.length && !RegExp(r'^[a-zA-Z]$').hasMatch(tokens[idx]);

  while (i < tokens.length) {
    if (RegExp(r'^[a-zA-Z]$').hasMatch(tokens[i])) {
      cmd = tokens[i++];
      if (cmd == 'Z' || cmd == 'z') {
        path.close();
        curX = startX;
        curY = startY;
        prevCmd = cmd;
        continue;
      }
    } else if (cmd == 'M') {
      cmd = 'L';
    } else if (cmd == 'm') {
      cmd = 'l';
    }

    switch (cmd) {
      case 'M':
        curX = nextNum();
        curY = nextNum();
        startX = curX;
        startY = curY;
        path.moveTo(curX, curY);
        while (isNum(i)) {
          curX = nextNum();
          curY = nextNum();
          path.lineTo(curX, curY);
        }
      case 'm':
        curX += nextNum();
        curY += nextNum();
        startX = curX;
        startY = curY;
        path.moveTo(curX, curY);
        while (isNum(i)) {
          curX += nextNum();
          curY += nextNum();
          path.lineTo(curX, curY);
        }
      case 'L':
        while (isNum(i)) {
          curX = nextNum();
          curY = nextNum();
          path.lineTo(curX, curY);
        }
      case 'l':
        while (isNum(i)) {
          curX += nextNum();
          curY += nextNum();
          path.lineTo(curX, curY);
        }
      case 'H':
        while (isNum(i)) {
          curX = nextNum();
          path.lineTo(curX, curY);
        }
      case 'h':
        while (isNum(i)) {
          curX += nextNum();
          path.lineTo(curX, curY);
        }
      case 'V':
        while (isNum(i)) {
          curY = nextNum();
          path.lineTo(curX, curY);
        }
      case 'v':
        while (isNum(i)) {
          curY += nextNum();
          path.lineTo(curX, curY);
        }
      case 'C':
        while (isNum(i)) {
          final x1 = nextNum();
          final y1 = nextNum();
          final x2 = nextNum();
          final y2 = nextNum();
          curX = nextNum();
          curY = nextNum();
          path.cubicTo(x1, y1, x2, y2, curX, curY);
          prevCtrlX = x2;
          prevCtrlY = y2;
        }
      case 'c':
        while (isNum(i)) {
          final x1 = curX + nextNum();
          final y1 = curY + nextNum();
          final x2 = curX + nextNum();
          final y2 = curY + nextNum();
          curX += nextNum();
          curY += nextNum();
          path.cubicTo(x1, y1, x2, y2, curX, curY);
          prevCtrlX = x2;
          prevCtrlY = y2;
        }
      case 'S':
        while (isNum(i)) {
          final rx = (prevCmd == 'C' || prevCmd == 'c' || prevCmd == 'S' || prevCmd == 's') ? 2 * curX - prevCtrlX : curX;
          final ry = (prevCmd == 'C' || prevCmd == 'c' || prevCmd == 'S' || prevCmd == 's') ? 2 * curY - prevCtrlY : curY;
          final x2 = nextNum();
          final y2 = nextNum();
          curX = nextNum();
          curY = nextNum();
          path.cubicTo(rx, ry, x2, y2, curX, curY);
          prevCtrlX = x2;
          prevCtrlY = y2;
        }
      case 's':
        while (isNum(i)) {
          final rx = (prevCmd == 'C' || prevCmd == 'c' || prevCmd == 'S' || prevCmd == 's') ? 2 * curX - prevCtrlX : curX;
          final ry = (prevCmd == 'C' || prevCmd == 'c' || prevCmd == 'S' || prevCmd == 's') ? 2 * curY - prevCtrlY : curY;
          final x2 = curX + nextNum();
          final y2 = curY + nextNum();
          curX += nextNum();
          curY += nextNum();
          path.cubicTo(rx, ry, x2, y2, curX, curY);
          prevCtrlX = x2;
          prevCtrlY = y2;
        }
      case 'Q':
        while (isNum(i)) {
          final x1 = nextNum();
          final y1 = nextNum();
          curX = nextNum();
          curY = nextNum();
          path.quadraticBezierTo(x1, y1, curX, curY);
        }
      case 'q':
        while (isNum(i)) {
          final x1 = curX + nextNum();
          final y1 = curY + nextNum();
          curX += nextNum();
          curY += nextNum();
          path.quadraticBezierTo(x1, y1, curX, curY);
        }
      default:
        i++;
    }
    prevCmd = cmd;
  }
  return path;
}
