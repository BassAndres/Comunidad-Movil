import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../utils/app_colors.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Coordenadas extraídas de OSM (Overpass API) — relaciones PumaBús CU
// PB 1:3809618  PB 3:3819676  PB 4:3819617  PB 5:3801340  PB 7:3820001
// PB 9:7485471  PB 10:7479130  PB 11:7412367  PB 13:9402608
// ─────────────────────────────────────────────────────────────────────────────

// Parada FI — sobre Circuito Escolar sur (~94 m del edificio)
const LatLng _kParadaFI  = LatLng(19.3308, -99.1831);
const double _kFIRadioM  = 140.0;
// Centro visual del campus para la vista inicial
const LatLng _kCampusCenter = LatLng(19.3280, -99.1820);

// Colores oficiales OSM
const Color _cPB1  = Color(0xFF8aad20); // verde-amarillo
const Color _cPB3  = Color(0xFF056037); // verde oscuro
const Color _cPB4  = Color(0xFF7f5823); // café
const Color _cPB5  = Color(0xFF229dcf); // azul
const Color _cPB7  = Color(0xFFe67e22); // naranja ← animado bus A
const Color _cPB9  = Color(0xFF9b59b6); // morado
const Color _cPB10 = Color(0xFFe74c3c); // rojo
const Color _cPB11 = Color(0xFF3498db); // azul claro
const Color _cPB13 = Color(0xFF7f8c8d); // gris

// ─── Ruta PB 1 (verde-amarillo) — Circuito Escolar Interior ──────────────────
const List<LatLng> _kPB1 = [
  LatLng(19.3242799,-99.1747697),LatLng(19.3248252,-99.1747912),LatLng(19.3251613,-99.1747845),
  LatLng(19.3254159,-99.1747707),LatLng(19.3260234,-99.1747510),LatLng(19.3268291,-99.1747403),
  LatLng(19.3274063,-99.1747924),LatLng(19.3280835,-99.1748632),LatLng(19.3286909,-99.1750024),
  LatLng(19.3290625,-99.1752975),LatLng(19.3294665,-99.1757277),LatLng(19.3298874,-99.1760854),
  LatLng(19.3304021,-99.1763991),LatLng(19.3309368,-99.1767250),LatLng(19.3313465,-99.1775289),
  LatLng(19.3316110,-99.1783492),LatLng(19.3320862,-99.1784817),LatLng(19.3323151,-99.1784461),
  LatLng(19.3326642,-99.1787356),LatLng(19.3331901,-99.1787100),LatLng(19.3336248,-99.1786845),
  LatLng(19.3339338,-99.1787688),LatLng(19.3341736,-99.1789891),LatLng(19.3344193,-99.1797499),
  LatLng(19.3346979,-99.1806007),LatLng(19.3350331,-99.1816816),LatLng(19.3351524,-99.1826593),
  LatLng(19.3352620,-99.1829057),LatLng(19.3351131,-99.1841249),LatLng(19.3350152,-99.1850097),
  LatLng(19.3349045,-99.1860274),LatLng(19.3347274,-99.1876020),LatLng(19.3345427,-99.1890941),
  LatLng(19.3344960,-99.1893365),LatLng(19.3343297,-99.1895378),LatLng(19.3336532,-99.1894964),
  LatLng(19.3331537,-99.1894561),LatLng(19.3321347,-99.1893333),LatLng(19.3314125,-99.1892448),
  LatLng(19.3310384,-99.1891828),LatLng(19.3306945,-99.1891351),
  // ── regreso al este (Circ. Escolar sur) ──
  LatLng(19.3319078,-99.1788019),LatLng(19.3310641,-99.1789211),LatLng(19.3304356,-99.1790855),
  LatLng(19.3299541,-99.1792670),LatLng(19.3295659,-99.1794702),
  // ── retorno por Circ. Investigación Científica ──
  LatLng(19.3303003,-99.1788759),LatLng(19.3310420,-99.1786473),LatLng(19.3313918,-99.1785879),
  LatLng(19.3314681,-99.1782884),LatLng(19.3312543,-99.1775725),LatLng(19.3309540,-99.1768609),
  LatLng(19.3304739,-99.1765503),LatLng(19.3294476,-99.1758582),LatLng(19.3288680,-99.1754228),
  LatLng(19.3277484,-99.1752787),LatLng(19.3268423,-99.1751391),LatLng(19.3260955,-99.1750629),
  LatLng(19.3256722,-99.1750675),LatLng(19.3251617,-99.1753033),LatLng(19.3248759,-99.1755477),
  LatLng(19.3244577,-99.1760954),LatLng(19.3239236,-99.1763875),LatLng(19.3234649,-99.1767545),
  LatLng(19.3229415,-99.1772408),LatLng(19.3224414,-99.1778403),LatLng(19.3223742,-99.1781874),
  LatLng(19.3221429,-99.1782343),LatLng(19.3221134,-99.1778813),LatLng(19.3224071,-99.1770551),
  LatLng(19.3225683,-99.1763424),LatLng(19.3229239,-99.1763494),LatLng(19.3232679,-99.1751311),
  LatLng(19.3236966,-99.1748431),
  // ── sección sur Circuito Escolar (parada FI ~94 m) ──
  LatLng(19.3308612,-99.1800149),LatLng(19.3308019,-99.1808696),LatLng(19.3307822,-99.1824174),
  LatLng(19.3307275,-99.1834785),LatLng(19.3307044,-99.1841939),LatLng(19.3306862,-99.1852243),
  LatLng(19.3305952,-99.1862619),LatLng(19.3304758,-99.1872183),LatLng(19.3303986,-99.1879249),
  LatLng(19.3303148,-99.1886851),LatLng(19.3304535,-99.1889681),
];

// ─── Ruta PB 3 (verde oscuro) — Exterior sur-oeste ───────────────────────────
const List<LatLng> _kPB3 = [
  LatLng(19.3244817,-99.1747504),LatLng(19.3248252,-99.1747912),LatLng(19.3256722,-99.1750675),
  LatLng(19.3251617,-99.1753033),LatLng(19.3248759,-99.1755477),LatLng(19.3244577,-99.1760954),
  LatLng(19.3242615,-99.1762607),LatLng(19.3239236,-99.1763875),LatLng(19.3234649,-99.1767545),
  LatLng(19.3231836,-99.1770167),LatLng(19.3229415,-99.1772408),LatLng(19.3225506,-99.1776142),
  LatLng(19.3223742,-99.1781874),LatLng(19.3221429,-99.1782343),LatLng(19.3221134,-99.1778813),
  LatLng(19.3224071,-99.1770551),LatLng(19.3221858,-99.1765688),LatLng(19.3215938,-99.1765479),
  LatLng(19.3209848,-99.1765045),LatLng(19.3201976,-99.1762883),LatLng(19.3190958,-99.1760581),
  LatLng(19.3185528,-99.1759892),LatLng(19.3178568,-99.1762885),LatLng(19.3173774,-99.1769840),
  LatLng(19.3170792,-99.1776864),LatLng(19.3170118,-99.1788186),LatLng(19.3171296,-99.1802920),
  LatLng(19.3173607,-99.1826113),LatLng(19.3176383,-99.1857667),LatLng(19.3177028,-99.1865820),
  LatLng(19.3170766,-99.1864796),LatLng(19.3152113,-99.1863523),LatLng(19.3138099,-99.1859615),
  LatLng(19.3123447,-99.1858539),LatLng(19.3111026,-99.1827925),LatLng(19.3107779,-99.1821397),
  LatLng(19.3090346,-99.1802990),LatLng(19.3078719,-99.1804146),
  // retorno
  LatLng(19.3093842,-99.1802523),LatLng(19.3102817,-99.1807295),LatLng(19.3110126,-99.1825698),
  LatLng(19.3117184,-99.1843390),LatLng(19.3111026,-99.1827925),LatLng(19.3143907,-99.1860050),
  LatLng(19.3175354,-99.1861965),
  LatLng(19.3138802,-99.1823934),LatLng(19.3111297,-99.1820470),LatLng(19.3104012,-99.1806197),
  LatLng(19.3098254,-99.1800282),LatLng(19.3087297,-99.1799985),LatLng(19.3081608,-99.1799738),
  LatLng(19.3090346,-99.1802990),LatLng(19.3110188,-99.1793178),LatLng(19.3139063,-99.1790130),
  LatLng(19.3175354,-99.1861965),LatLng(19.3172891,-99.1832223),LatLng(19.3169478,-99.1814378),
  LatLng(19.3168742,-99.1787781),LatLng(19.3171058,-99.1771445),LatLng(19.3178039,-99.1760872),
  LatLng(19.3186451,-99.1758051),LatLng(19.3202527,-99.1761111),LatLng(19.3212745,-99.1762713),
  LatLng(19.3225683,-99.1763424),LatLng(19.3229239,-99.1763494),LatLng(19.3232679,-99.1751311),
  LatLng(19.3236966,-99.1748431),
];

// ─── Ruta PB 4 (café) — Estadio / Pedregal ───────────────────────────────────
const List<LatLng> _kPB4 = [
  LatLng(19.3246880,-99.1752562),LatLng(19.3253473,-99.1748611),LatLng(19.3255811,-99.1747790),
  LatLng(19.3251617,-99.1753033),LatLng(19.3247022,-99.1757919),LatLng(19.3242615,-99.1762607),
  LatLng(19.3234649,-99.1767545),LatLng(19.3229415,-99.1772408),LatLng(19.3223742,-99.1781874),
  LatLng(19.3224092,-99.1784859),LatLng(19.3227775,-99.1796007),LatLng(19.3233534,-99.1813598),
  LatLng(19.3237910,-99.1824587),LatLng(19.3243876,-99.1822974),LatLng(19.3250679,-99.1816976),
  LatLng(19.3254883,-99.1816954),LatLng(19.3250647,-99.1825917),LatLng(19.3246300,-99.1830403),
  LatLng(19.3240490,-99.1838145),LatLng(19.3235571,-99.1847698),LatLng(19.3231454,-99.1855751),
  LatLng(19.3231123,-99.1861638),LatLng(19.3232473,-99.1867482),LatLng(19.3236584,-99.1875966),
  LatLng(19.3243444,-99.1877762),LatLng(19.3255416,-99.1879585),LatLng(19.3270385,-99.1881597),
  LatLng(19.3272768,-99.1884248),LatLng(19.3271817,-99.1894134),LatLng(19.3268099,-99.1894745),
  LatLng(19.3252464,-99.1893887),LatLng(19.3249393,-99.1899119),LatLng(19.3246693,-99.1909007),
  LatLng(19.3243021,-99.1916082),LatLng(19.3236579,-99.1925250),LatLng(19.3228817,-99.1930944),
  LatLng(19.3223810,-99.1937314),LatLng(19.3224932,-99.1942502),LatLng(19.3225909,-99.1948051),
  LatLng(19.3222119,-99.1946593),LatLng(19.3214213,-99.1941821),LatLng(19.3211235,-99.1937883),
  LatLng(19.3213895,-99.1930173),LatLng(19.3228392,-99.1923859),LatLng(19.3235854,-99.1919134),
  LatLng(19.3245291,-99.1909274),LatLng(19.3247416,-99.1898485),LatLng(19.3251293,-99.1888443),
  LatLng(19.3251540,-99.1882631),LatLng(19.3241093,-99.1879825),LatLng(19.3230976,-99.1876029),
  LatLng(19.3226545,-99.1852991),LatLng(19.3228889,-99.1843955),LatLng(19.3235322,-99.1828660),
  LatLng(19.3234843,-99.1822388),LatLng(19.3228684,-99.1806716),LatLng(19.3222451,-99.1790547),
  LatLng(19.3221029,-99.1781262),LatLng(19.3221572,-99.1776212),LatLng(19.3224071,-99.1770551),
  LatLng(19.3231063,-99.1764219),LatLng(19.3237733,-99.1761894),LatLng(19.3244152,-99.1757562),
  LatLng(19.3245221,-99.1755026),
];

// ─── Ruta PB 5 (azul) — Circuito Escolar Exterior ────────────────────────────
const List<LatLng> _kPB5 = [
  LatLng(19.3244868,-99.1748080),LatLng(19.3251613,-99.1747845),LatLng(19.3260234,-99.1747510),
  LatLng(19.3268291,-99.1747403),LatLng(19.3274063,-99.1747924),LatLng(19.3280835,-99.1748632),
  LatLng(19.3286909,-99.1750024),LatLng(19.3290625,-99.1752975),LatLng(19.3294665,-99.1757277),
  LatLng(19.3298874,-99.1760854),LatLng(19.3304021,-99.1763991),LatLng(19.3309368,-99.1767250),
  LatLng(19.3313465,-99.1775289),LatLng(19.3316110,-99.1783492),LatLng(19.3320862,-99.1784817),
  LatLng(19.3323151,-99.1784461),LatLng(19.3327770,-99.1783646),LatLng(19.3335381,-99.1783237),
  LatLng(19.3337546,-99.1784217),LatLng(19.3341405,-99.1787841),LatLng(19.3344650,-99.1797274),
  LatLng(19.3348145,-99.1807623),LatLng(19.3351929,-99.1818686),LatLng(19.3356553,-99.1832696),
  LatLng(19.3361531,-99.1847548),LatLng(19.3363973,-99.1854681),LatLng(19.3362585,-99.1856836),
  LatLng(19.3360178,-99.1856294),
  // regreso (limpio): retorno al sur y oeste
  LatLng(19.3303003,-99.1788759),LatLng(19.3313918,-99.1785879),LatLng(19.3314681,-99.1782884),
  LatLng(19.3312543,-99.1775725),LatLng(19.3309540,-99.1768609),LatLng(19.3304739,-99.1765503),
  LatLng(19.3294476,-99.1758582),LatLng(19.3288680,-99.1754228),LatLng(19.3277484,-99.1752787),
  LatLng(19.3268423,-99.1751391),LatLng(19.3260955,-99.1750629),LatLng(19.3256722,-99.1750675),
  LatLng(19.3251617,-99.1753033),LatLng(19.3248759,-99.1755477),LatLng(19.3244577,-99.1760954),
  LatLng(19.3239236,-99.1763875),LatLng(19.3234649,-99.1767545),LatLng(19.3229415,-99.1772408),
  LatLng(19.3224414,-99.1778403),LatLng(19.3223742,-99.1781874),LatLng(19.3221429,-99.1782343),
  LatLng(19.3221572,-99.1776212),LatLng(19.3224071,-99.1770551),LatLng(19.3225683,-99.1763424),
  LatLng(19.3229239,-99.1763494),LatLng(19.3232679,-99.1751311),LatLng(19.3236966,-99.1748431),
  // vuelta exterior oeste (Way 26967126 + 287220981)
  LatLng(19.3358520,-99.1839789),LatLng(19.3356313,-99.1838847),LatLng(19.3354407,-99.1841272),
  LatLng(19.3353163,-99.1848573),LatLng(19.3351195,-99.1860436),LatLng(19.3349581,-99.1870914),
  LatLng(19.3346805,-99.1889278),LatLng(19.3346340,-99.1893991),LatLng(19.3344749,-99.1893801),
  LatLng(19.3347274,-99.1876020),LatLng(19.3349045,-99.1860274),LatLng(19.3351131,-99.1841249),
  LatLng(19.3352620,-99.1829057),LatLng(19.3350331,-99.1816816),LatLng(19.3344193,-99.1797499),
  LatLng(19.3339338,-99.1787688),LatLng(19.3323268,-99.1787505),LatLng(19.3319078,-99.1788019),
  LatLng(19.3310641,-99.1789211),LatLng(19.3304356,-99.1790855),LatLng(19.3295659,-99.1794702),
];

// ─── Ruta PB 7 (naranja) — Circuito Escolar + Av. Exterior ◄ ANIMADA ─────────
const List<LatLng> _kPB7 = [
  LatLng(19.3306945,-99.1891351),LatLng(19.3310384,-99.1891828),LatLng(19.3316934,-99.1894349),
  LatLng(19.3319524,-99.1894545),LatLng(19.3321309,-99.1897004),LatLng(19.3319148,-99.1899140),
  LatLng(19.3313045,-99.1898386),LatLng(19.3306885,-99.1901883),LatLng(19.3302028,-99.1903626),
  LatLng(19.3297994,-99.1907306),LatLng(19.3293142,-99.1915113),LatLng(19.3290874,-99.1919281),
  LatLng(19.3290812,-99.1922874),LatLng(19.3291809,-99.1927854),LatLng(19.3294239,-99.1932995),
  LatLng(19.3301611,-99.1933541),LatLng(19.3306211,-99.1937015),LatLng(19.3312246,-99.1941681),
  LatLng(19.3318130,-99.1946485),LatLng(19.3325780,-99.1946619),LatLng(19.3332136,-99.1944789),
  LatLng(19.3335497,-99.1939862),LatLng(19.3336149,-99.1925374),LatLng(19.3336332,-99.1919055),
  LatLng(19.3334024,-99.1911752),LatLng(19.3335054,-99.1906810),LatLng(19.3333694,-99.1904481),
  LatLng(19.3332218,-99.1900661),LatLng(19.3322988,-99.1895829),LatLng(19.3326417,-99.1895374),
  LatLng(19.3330728,-99.1895967),LatLng(19.3335446,-99.1894825),LatLng(19.3342212,-99.1895757),
  LatLng(19.3344749,-99.1893801),LatLng(19.3345427,-99.1890941),LatLng(19.3347274,-99.1876020),
  LatLng(19.3349045,-99.1860274),LatLng(19.3350569,-99.1846331),LatLng(19.3351131,-99.1841249),
  LatLng(19.3351779,-99.1835372),LatLng(19.3352620,-99.1829057),LatLng(19.3350331,-99.1816816),
  LatLng(19.3347968,-99.1809003),LatLng(19.3344193,-99.1797499),LatLng(19.3341736,-99.1789891),
  LatLng(19.3336248,-99.1786845),LatLng(19.3326642,-99.1787356),LatLng(19.3319078,-99.1788019),
  LatLng(19.3313443,-99.1792153),LatLng(19.3309271,-99.1798109),LatLng(19.3308254,-99.1803542),
  LatLng(19.3308019,-99.1808696),LatLng(19.3307822,-99.1824174),LatLng(19.3307275,-99.1834785),
  LatLng(19.3307044,-99.1841939),LatLng(19.3306862,-99.1852243),LatLng(19.3305952,-99.1862619),
  LatLng(19.3304758,-99.1872183),LatLng(19.3303986,-99.1879249),LatLng(19.3303148,-99.1886851),
  LatLng(19.3304535,-99.1889681),
];

// ─── Ruta PB 9 (morado) — Circuito Exterior norte ────────────────────────────
const List<LatLng> _kPB9 = [
  LatLng(19.3321598,-99.1787690),LatLng(19.3319078,-99.1788019),LatLng(19.3310641,-99.1789211),
  LatLng(19.3304356,-99.1790855),LatLng(19.3295659,-99.1794702),LatLng(19.3282729,-99.1802124),
  LatLng(19.3272626,-99.1808318),LatLng(19.3260503,-99.1816090),LatLng(19.3254643,-99.1821776),
  LatLng(19.3248229,-99.1828439),LatLng(19.3242518,-99.1834643),LatLng(19.3238986,-99.1841086),
  LatLng(19.3233724,-99.1851357),LatLng(19.3231454,-99.1855751),LatLng(19.3231123,-99.1861638),
  LatLng(19.3232473,-99.1867482),LatLng(19.3236584,-99.1875966),LatLng(19.3243444,-99.1877762),
  LatLng(19.3252203,-99.1879101),LatLng(19.3267134,-99.1881090),LatLng(19.3273401,-99.1881966),
  LatLng(19.3281520,-99.1887453),LatLng(19.3291791,-99.1889532),LatLng(19.3300745,-99.1890547),
  LatLng(19.3306945,-99.1891351),LatLng(19.3310384,-99.1891828),LatLng(19.3320289,-99.1893203),
  LatLng(19.3331144,-99.1894534),LatLng(19.3342212,-99.1895757),LatLng(19.3344749,-99.1893801),
  LatLng(19.3347274,-99.1876020),LatLng(19.3349554,-99.1856027),LatLng(19.3351131,-99.1841249),
  LatLng(19.3351779,-99.1835372),LatLng(19.3352620,-99.1829057),LatLng(19.3350331,-99.1816816),
  LatLng(19.3344193,-99.1797499),LatLng(19.3341736,-99.1789891),LatLng(19.3336248,-99.1786845),
  LatLng(19.3326642,-99.1787356),LatLng(19.3323268,-99.1787505),
];

// ─── Ruta PB 10 (rojo) — sur CU / Copilco ────────────────────────────────────
const List<LatLng> _kPB10 = [
  LatLng(19.3107779,-99.1821397),LatLng(19.3105603,-99.1814196),LatLng(19.3102817,-99.1807295),
  LatLng(19.3098514,-99.1803446),LatLng(19.3090346,-99.1802990),LatLng(19.3082937,-99.1803793),
  LatLng(19.3078719,-99.1804146),LatLng(19.3081608,-99.1799738),LatLng(19.3089978,-99.1799644),
  LatLng(19.3100303,-99.1801458),LatLng(19.3109954,-99.1819572),LatLng(19.3115883,-99.1834941),
  LatLng(19.3118867,-99.1844397),LatLng(19.3119899,-99.1852439),LatLng(19.3127797,-99.1857547),
  LatLng(19.3138099,-99.1859615),LatLng(19.3148468,-99.1860409),LatLng(19.3157022,-99.1861406),
  LatLng(19.3172846,-99.1863205),LatLng(19.3175354,-99.1861965),LatLng(19.3175077,-99.1854541),
  LatLng(19.3173422,-99.1836204),LatLng(19.3170851,-99.1821473),LatLng(19.3168965,-99.1807711),
  LatLng(19.3168818,-99.1796149),LatLng(19.3168742,-99.1787781),LatLng(19.3169495,-99.1776476),
  LatLng(19.3171058,-99.1771445),LatLng(19.3175158,-99.1763561),LatLng(19.3182662,-99.1758634),
  LatLng(19.3195704,-99.1759536),LatLng(19.3205127,-99.1761669),LatLng(19.3212745,-99.1762713),
  LatLng(19.3215938,-99.1765479),LatLng(19.3209848,-99.1765045),LatLng(19.3196158,-99.1761689),
  LatLng(19.3185528,-99.1759892),LatLng(19.3178039,-99.1760872),LatLng(19.3173774,-99.1769840),
  LatLng(19.3170311,-99.1779667),LatLng(19.3170118,-99.1788186),LatLng(19.3172233,-99.1806141),
  LatLng(19.3176383,-99.1857667),LatLng(19.3178551,-99.1883596),LatLng(19.3181479,-99.1887921),
  LatLng(19.3198128,-99.1889620),LatLng(19.3218131,-99.1891974),LatLng(19.3241266,-99.1894904),
  LatLng(19.3250730,-99.1891760),LatLng(19.3249887,-99.1897728),LatLng(19.3246693,-99.1909007),
  LatLng(19.3239060,-99.1921983),LatLng(19.3225293,-99.1934019),LatLng(19.3224932,-99.1942502),
  LatLng(19.3225909,-99.1948051),LatLng(19.3222119,-99.1946593),LatLng(19.3214213,-99.1941821),
  LatLng(19.3213895,-99.1930173),LatLng(19.3228392,-99.1923859),LatLng(19.3235854,-99.1919134),
  LatLng(19.3242826,-99.1903766),LatLng(19.3236919,-99.1897081),LatLng(19.3219657,-99.1894932),
  LatLng(19.3200473,-99.1891053),LatLng(19.3177524,-99.1883197),LatLng(19.3176894,-99.1876038),
  LatLng(19.3175447,-99.1866357),LatLng(19.3148780,-99.1863360),LatLng(19.3130849,-99.1861203),
  LatLng(19.3115187,-99.1857383),LatLng(19.3111247,-99.1868175),LatLng(19.3109806,-99.1865428),
  LatLng(19.3098127,-99.1864544),LatLng(19.3090882,-99.1861098),LatLng(19.3082963,-99.1851028),
  LatLng(19.3090407,-99.1858713),LatLng(19.3101113,-99.1805263),LatLng(19.3107779,-99.1821397),
];

// ─── Ruta PB 11 (azul claro) — Av. Universidad / Pedregal ────────────────────
const List<LatLng> _kPB11 = [
  LatLng(19.3340355,-99.1960307),LatLng(19.3329625,-99.1963424),LatLng(19.3318741,-99.1958109),
  LatLng(19.3306176,-99.1950307),LatLng(19.3287139,-99.1947893),LatLng(19.3263479,-99.1948088),
  LatLng(19.3241298,-99.1948647),LatLng(19.3228353,-99.1948562),LatLng(19.3225909,-99.1948051),
  LatLng(19.3241298,-99.1948647),LatLng(19.3263479,-99.1948088),LatLng(19.3287139,-99.1947893),
  LatLng(19.3299511,-99.1946793),LatLng(19.3303054,-99.1948005),
  LatLng(19.3222119,-99.1946593),LatLng(19.3214213,-99.1941821),LatLng(19.3211235,-99.1937883),
  LatLng(19.3213895,-99.1930173),LatLng(19.3228392,-99.1923859),LatLng(19.3235854,-99.1919134),
  LatLng(19.3245291,-99.1909274),LatLng(19.3247416,-99.1898485),LatLng(19.3249296,-99.1894516),
  LatLng(19.3251293,-99.1888443),LatLng(19.3241093,-99.1879825),LatLng(19.3230976,-99.1876029),
  LatLng(19.3226545,-99.1852991),LatLng(19.3230064,-99.1839823),LatLng(19.3235322,-99.1828660),
  LatLng(19.3240824,-99.1877443),LatLng(19.3252203,-99.1879101),LatLng(19.3270385,-99.1881597),
  LatLng(19.3281520,-99.1887453),LatLng(19.3291791,-99.1889532),LatLng(19.3306945,-99.1891351),
  LatLng(19.3316934,-99.1894349),LatLng(19.3319524,-99.1894545),LatLng(19.3321309,-99.1897004),
  LatLng(19.3313146,-99.1893938),LatLng(19.3307658,-99.1899704),LatLng(19.3301827,-99.1901815),
  LatLng(19.3295328,-99.1907203),LatLng(19.3291155,-99.1916989),LatLng(19.3291809,-99.1927854),
  LatLng(19.3299487,-99.1940578),LatLng(19.3307363,-99.1947341),LatLng(19.3316167,-99.1950756),
  LatLng(19.3326864,-99.1950996),LatLng(19.3334592,-99.1946294),LatLng(19.3338058,-99.1939527),
  LatLng(19.3341438,-99.1919572),LatLng(19.3340856,-99.1914353),LatLng(19.3344550,-99.1909477),
  LatLng(19.3348580,-99.1912530),LatLng(19.3367297,-99.1910953),LatLng(19.3360656,-99.1907796),
  LatLng(19.3351416,-99.1907261),LatLng(19.3348846,-99.1913221),LatLng(19.3349700,-99.1919838),
  LatLng(19.3350188,-99.1923069),LatLng(19.3350119,-99.1929851),LatLng(19.3348388,-99.1935366),
  LatLng(19.3344373,-99.1945503),LatLng(19.3343839,-99.1952364),LatLng(19.3342373,-99.1957558),
  LatLng(19.3340355,-99.1960307),
];

// ─── Ruta PB 13 (gris) — Av. Insurgentes / hospitales ───────────────────────
const List<LatLng> _kPB13 = [
  LatLng(19.3306945,-99.1891351),LatLng(19.3310384,-99.1891828),LatLng(19.3320289,-99.1893203),
  LatLng(19.3331144,-99.1894534),LatLng(19.3342212,-99.1895757),LatLng(19.3344749,-99.1893801),
  LatLng(19.3347274,-99.1876020),LatLng(19.3349554,-99.1856027),LatLng(19.3351131,-99.1841249),
  LatLng(19.3352620,-99.1829057),LatLng(19.3350331,-99.1816816),LatLng(19.3344193,-99.1797499),
  LatLng(19.3339338,-99.1787688),LatLng(19.3319078,-99.1788019),LatLng(19.3308612,-99.1800149),
  LatLng(19.3307822,-99.1824174),LatLng(19.3307275,-99.1834785),LatLng(19.3304758,-99.1872183),
  LatLng(19.3304535,-99.1889681),
  // segmento sur externo
  LatLng(19.3177028,-99.1865820),LatLng(19.3170766,-99.1864796),LatLng(19.3152113,-99.1863523),
  LatLng(19.3140419,-99.1789795),LatLng(19.3139295,-99.1800342),LatLng(19.3140958,-99.1815226),
  LatLng(19.3138802,-99.1823934),LatLng(19.3111297,-99.1820470),LatLng(19.3104012,-99.1806197),
  LatLng(19.3093600,-99.1799456),LatLng(19.3081608,-99.1799738),LatLng(19.3090346,-99.1802990),
  LatLng(19.3102817,-99.1807295),LatLng(19.3111026,-99.1827925),LatLng(19.3117184,-99.1843390),
  LatLng(19.3115502,-99.1868651),LatLng(19.3109806,-99.1865428),LatLng(19.3094778,-99.1864862),
  LatLng(19.3090882,-99.1861098),LatLng(19.3082963,-99.1851028),
  LatLng(19.3130849,-99.1861203),LatLng(19.3152113,-99.1863523),LatLng(19.3170766,-99.1864796),
  LatLng(19.3176177,-99.1869563),LatLng(19.3179493,-99.1888164),LatLng(19.3198738,-99.1890866),
  LatLng(19.3218976,-99.1892102),LatLng(19.3241046,-99.1899301),LatLng(19.3249267,-99.1899649),
  LatLng(19.3254796,-99.1893077),LatLng(19.3268099,-99.1894745),LatLng(19.3273285,-99.1900922),
  LatLng(19.3281408,-99.1898268),LatLng(19.3290041,-99.1896658),LatLng(19.3300709,-99.1896587),
  LatLng(19.3310388,-99.1897872),LatLng(19.3319148,-99.1899140),LatLng(19.3321309,-99.1897004),
  LatLng(19.3316934,-99.1894349),LatLng(19.3310384,-99.1891828),LatLng(19.3306945,-99.1891351),
  LatLng(19.3296371,-99.1890068),LatLng(19.3283250,-99.1888340),LatLng(19.3270385,-99.1881597),
  LatLng(19.3255416,-99.1879585),LatLng(19.3252464,-99.1893887),LatLng(19.3242563,-99.1894996),
  LatLng(19.3225909,-99.1948051),LatLng(19.3213895,-99.1930173),LatLng(19.3228392,-99.1923859),
  LatLng(19.3239060,-99.1921983),LatLng(19.3245534,-99.1911233),LatLng(19.3248564,-99.1902666),
  LatLng(19.3177028,-99.1865820),
];

// ─── Utilidades ───────────────────────────────────────────────────────────────

double _haversineM(LatLng a, LatLng b) {
  const R = 6371000.0;
  final lat1 = a.latitude  * math.pi / 180;
  final lat2 = b.latitude  * math.pi / 180;
  final dLat = (b.latitude  - a.latitude)  * math.pi / 180;
  final dLon = (b.longitude - a.longitude) * math.pi / 180;
  final x = math.sin(dLat/2)*math.sin(dLat/2) +
            math.cos(lat1)*math.cos(lat2)*math.sin(dLon/2)*math.sin(dLon/2);
  return R * 2 * math.asin(math.sqrt(x));
}

LatLng _lerp(LatLng a, LatLng b, double t) => LatLng(
  a.latitude  + (b.latitude  - a.latitude)  * t,
  a.longitude + (b.longitude - a.longitude) * t,
);

// Corta la lista en segmentos continuos (elimina "saltos" de más de maxM metros)
List<List<LatLng>> _splitAtJumps(List<LatLng> pts, {double maxM = 350}) {
  if (pts.length < 2) return pts.isEmpty ? [] : [pts];
  final out = <List<LatLng>>[];
  var seg = <LatLng>[pts[0]];
  for (int i = 1; i < pts.length; i++) {
    if (_haversineM(pts[i - 1], pts[i]) > maxM) {
      if (seg.length >= 2) out.add(seg);
      seg = [pts[i]];
    } else {
      seg.add(pts[i]);
    }
  }
  if (seg.length >= 2) out.add(seg);
  return out;
}

String _etaLabel(double mins) {
  if (mins <= 0.5) return 'En Parada';
  if (mins < 1.5)  return '~1 min';
  return '~${mins.round()} min';
}

// ─── Data class ───────────────────────────────────────────────────────────────

class _StatusData {
  final String label, detail, eta;
  final Color color;
  final bool boarding;
  const _StatusData({
    required this.label, required this.detail,
    required this.eta,   required this.color, required this.boarding,
  });
}

// ─── HomeScreen ───────────────────────────────────────────────────────────────

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MapController _mapCtrl = MapController();

  // PB 7 — bus animado A
  int    _idx7  = 0;
  double _prog7 = 0.0;
  // PB 1 — bus animado B (desfasado)
  int    _idx1  = 18;
  double _prog1 = 0.0;

  int    _nodos = 0;
  Timer? _timer;

  static const _kStep = 0.004; // ~12.5 s/segmento → ~12 min/vuelta

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (!mounted) return;
      setState(() {
        _prog7 += _kStep;
        if (_prog7 >= 1.0) {
          _prog7 -= 1.0;
          _idx7 = (_idx7 + 1) % _kPB7.length;
        }
        _prog1 += _kStep;
        if (_prog1 >= 1.0) {
          _prog1 -= 1.0;
          _idx1 = (_idx1 + 1) % _kPB1.length;
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  LatLng get _busPB7 {
    final next = (_idx7 + 1) % _kPB7.length;
    return _lerp(_kPB7[_idx7], _kPB7[next], _prog7);
  }

  LatLng get _busPB1 {
    final next = (_idx1 + 1) % _kPB1.length;
    return _lerp(_kPB1[_idx1], _kPB1[next], _prog1);
  }

  bool get _boardingPB7 => _haversineM(_busPB7, _kParadaFI) < _kFIRadioM;
  bool get _boardingPB1 => _haversineM(_busPB1, _kParadaFI) < _kFIRadioM;

  double _segToFI(int idx, double prog, List<LatLng> ruta) {
    double dist = 0;
    int cur = idx;
    double p = prog;
    for (int i = 0; i < ruta.length; i++) {
      final ni = (cur + 1) % ruta.length;
      dist += (1 - p);
      if (_haversineM(ruta[ni], _kParadaFI) < _kFIRadioM) return dist;
      cur = ni; p = 0.0;
    }
    return dist;
  }

  _StatusData get _status {
    if (_boardingPB7) {
      return const _StatusData(
        label: 'Ruta 7 · Circuito Escolar',
        detail: '💡 ESTADO: ABORDAR — Camión en parada',
        eta: '¡En Parada!', color: _cPB7, boarding: true,
      );
    }
    if (_boardingPB1) {
      return const _StatusData(
        label: 'Ruta 1 · Circuito Interior',
        detail: '💡 ESTADO: ABORDAR — Camión en parada',
        eta: '¡En Parada!', color: _cPB1, boarding: true,
      );
    }
    final s7 = _segToFI(_idx7, _prog7, _kPB7);
    final s1 = _segToFI(_idx1, _prog1, _kPB1);
    final r7Closer = s7 <= s1;
    final mins = ((r7Closer ? s7 : s1) * 0.2).clamp(0.5, 60.0);
    return _StatusData(
      label:  r7Closer ? 'Ruta 7 · Circuito Escolar' : 'Ruta 1 · Circuito Interior',
      detail: '💡 SUGERENCIA: ESPERAR — Camión en camino',
      eta:    _etaLabel(mins),
      color:  r7Closer ? _cPB7 : _cPB1,
      boarding: false,
    );
  }

  // ── Bottom sheet ────────────────────────────────────────────────────────────

  void _openReport() {
    String? sel;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [BoxShadow(color: Colors.black.withAlpha(36), blurRadius: 32)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: AppColors.lightGray, borderRadius: BorderRadius.circular(2)),
              )),
              const SizedBox(height: 22),
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.darkNavy.withAlpha(20),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.add_road_rounded, size: 20, color: AppColors.darkNavy),
                ),
                const SizedBox(width: 12),
                const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('¿Qué ruta deseas reportar?',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
                  Text('Tu reporte es anónimo.',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ]),
              ]),
              const SizedBox(height: 20),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _RouteChip(label: 'Ruta 1', color: _cPB1, selected: sel=='1', onTap: ()=>set(()=>sel='1')),
                _RouteChip(label: 'Ruta 3', color: _cPB3, selected: sel=='3', onTap: ()=>set(()=>sel='3')),
                _RouteChip(label: 'Ruta 4', color: _cPB4, selected: sel=='4', onTap: ()=>set(()=>sel='4')),
                _RouteChip(label: 'Ruta 5', color: _cPB5, selected: sel=='5', onTap: ()=>set(()=>sel='5')),
                _RouteChip(label: 'Ruta 7', color: _cPB7, selected: sel=='7', onTap: ()=>set(()=>sel='7')),
                _RouteChip(label: 'Ruta 9', color: _cPB9, selected: sel=='9', onTap: ()=>set(()=>sel='9')),
                _RouteChip(label: 'Ruta 10',color: _cPB10,selected: sel=='10',onTap: ()=>set(()=>sel='10')),
                _RouteChip(label: 'Ruta 11',color: _cPB11,selected: sel=='11',onTap: ()=>set(()=>sel='11')),
                _RouteChip(label: 'Ruta 13',color: _cPB13,selected: sel=='13',onTap: ()=>set(()=>sel='13')),
              ]),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity, height: 54,
                child: ElevatedButton(
                  onPressed: sel == null ? null : () {
                    Navigator.pop(ctx);
                    setState(() => _nodos++);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Row(children: [
                        const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                        const SizedBox(width: 12),
                        Expanded(child: Text(
                          '¡Reporte Ruta $sel enviado! +1 Nodo 🪙',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        )),
                      ]),
                      backgroundColor: const Color(0xFF1B5E20),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                      duration: const Duration(seconds: 3),
                    ));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.darkNavy,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.lightGray,
                    disabledForegroundColor: AppColors.textSecondary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Confirmar Reporte',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final st  = _status;
    final pos7 = _busPB7;
    final pos1 = _busPB1;
    final topPad = MediaQuery.of(context).padding.top + kToolbarHeight + 10;

    // Polylines con segmentos cortados (elimina líneas diagonales)
    final polylines = <Polyline>[];
    for (final entry in [
      (_kPB13, _cPB13, 3.5), (_kPB11, _cPB11, 3.5), (_kPB10, _cPB10, 3.5),
      (_kPB4,  _cPB4,  4.0), (_kPB9,  _cPB9,  4.5), (_kPB3,  _cPB3,  4.5),
      (_kPB5,  _cPB5,  5.0), (_kPB1,  _cPB1,  5.5), (_kPB7,  _cPB7,  5.5),
    ]) {
      final pts   = entry.$1 as List<LatLng>;
      final color = entry.$2 as Color;
      final width = entry.$3 as double;
      for (final seg in _splitAtJumps(pts)) {
        polylines.add(Polyline(
          points: seg,
          color: color.withAlpha(200),
          strokeWidth: width,
          strokeCap: StrokeCap.round,
          strokeJoin: StrokeJoin.round,
        ));
      }
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.white.withAlpha(245),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        title: Row(children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: AppColors.darkNavy, borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.directions_bus_rounded, size: 18, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Text('Comunidad Móvil',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.darkNavy, fontWeight: FontWeight.w700)),
        ]),
        actions: [
          if (_nodos > 0)
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Container(
                key: ValueKey(_nodos),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFFFCC02)),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Text('🪙', style: TextStyle(fontSize: 14)),
                  const SizedBox(width: 4),
                  Text('$_nodos Nodos',
                    style: const TextStyle(fontSize: 13,
                      fontWeight: FontWeight.w700, color: Color(0xFFBF5000))),
                ]),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: AppColors.slateGray),
            onPressed: () {},
          ),
          const SizedBox(width: 4),
        ],
      ),

      body: Stack(children: [

        FlutterMap(
          mapController: _mapCtrl,
          options: MapOptions(
            initialCenter: _kCampusCenter,
            initialZoom: 14.8,
            minZoom: 12.0,
            maxZoom: 19.0,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.drag |
                     InteractiveFlag.scrollWheelZoom |
                     InteractiveFlag.doubleTapZoom |
                     InteractiveFlag.pinchZoom |
                     InteractiveFlag.flingAnimation,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.comunidadmovil.app',
              maxZoom: 19,
            ),
            PolylineLayer(polylines: polylines),
            MarkerLayer(markers: [
              Marker(
                point: _kParadaFI, width: 46, height: 46,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.darkNavy, width: 2.5),
                    boxShadow: [BoxShadow(
                      color: Colors.black.withAlpha(50), blurRadius: 8)],
                  ),
                  child: const Icon(Icons.place_rounded,
                    size: 22, color: AppColors.darkNavy),
                ),
              ),
              Marker(
                point: pos7, width: 36, height: 36,
                child: const _BusMarker(color: _cPB7, label: '7'),
              ),
              Marker(
                point: pos1, width: 36, height: 36,
                child: const _BusMarker(color: _cPB1, label: '1'),
              ),
            ]),
          ],
        ),

        // Status card
        Positioned(
          top: topPad, left: 16, right: 16,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (child, anim) =>
              FadeTransition(opacity: anim, child: child),
            child: _StatusCard(
              key: ValueKey('${st.label}${st.boarding}'), data: st),
          ),
        ),

        // Botón centrar
        Positioned(
          right: 16, bottom: 148,
          child: FloatingActionButton.small(
            heroTag: 'center',
            onPressed: () => _mapCtrl.move(_kCampusCenter, 14.8),
            backgroundColor: Colors.white,
            foregroundColor: AppColors.darkNavy,
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.my_location_rounded),
          ),
        ),

        // Panel inferior
        Positioned(
          left: 0, right: 0, bottom: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [BoxShadow(
                color: Colors.black.withAlpha(26),
                blurRadius: 20, offset: const Offset(0, -4))],
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 36, height: 4,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: AppColors.lightGray, borderRadius: BorderRadius.circular(2)),
              ),
              // Leyenda compacta de rutas
              Wrap(spacing: 6, runSpacing: 6, children: [
                _RoutePill(color: _cPB1,  label: 'R1'),
                _RoutePill(color: _cPB3,  label: 'R3'),
                _RoutePill(color: _cPB4,  label: 'R4'),
                _RoutePill(color: _cPB5,  label: 'R5'),
                _RoutePill(color: _cPB7,  label: 'R7'),
                _RoutePill(color: _cPB9,  label: 'R9'),
                _RoutePill(color: _cPB10, label: 'R10'),
                _RoutePill(color: _cPB11, label: 'R11'),
                _RoutePill(color: _cPB13, label: 'R13'),
                _PulsingDot(),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Text('En vivo',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ),
              ]),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity, height: 56,
                child: ElevatedButton.icon(
                  onPressed: _openReport,
                  icon: const Icon(Icons.add_road_rounded, size: 22),
                  label: const Text('Reportar Ruta',
                    style: TextStyle(fontSize: 17,
                      fontWeight: FontWeight.w600, letterSpacing: 0.3)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.darkNavy,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

// ─── Widgets ─────────────────────────────────────────────────────────────────

class _StatusCard extends StatelessWidget {
  final _StatusData data;
  const _StatusCard({super.key, required this.data});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    decoration: BoxDecoration(
      color: data.boarding ? data.color.withAlpha(22) : Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: data.boarding
          ? Border.all(color: data.color.withAlpha(100), width: 1.5)
          : null,
      boxShadow: [BoxShadow(
        color: Colors.black.withAlpha(33), blurRadius: 18,
        offset: const Offset(0, 5))],
    ),
    child: Row(children: [
      Container(width: 4, height: 40,
        decoration: BoxDecoration(
          color: data.color, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 14),
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(data.label, style: const TextStyle(
            fontSize: 13, fontWeight: FontWeight.w700,
            color: AppColors.textPrimary)),
          const SizedBox(height: 2),
          Text(data.detail, style: const TextStyle(
            fontSize: 11, color: AppColors.textSecondary),
            overflow: TextOverflow.ellipsis),
        ],
      )),
      const SizedBox(width: 12),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: data.color.withAlpha(30),
          borderRadius: BorderRadius.circular(10)),
        child: Text(data.eta, style: TextStyle(
          fontSize: 14, fontWeight: FontWeight.w800, color: data.color)),
      ),
    ]),
  );
}

class _BusMarker extends StatelessWidget {
  final Color color;
  final String label;
  const _BusMarker({required this.color, required this.label});
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: color, shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 2),
      boxShadow: [BoxShadow(
        color: color.withAlpha(140), blurRadius: 10, spreadRadius: 1)],
    ),
    child: Center(child: Text(label,
      style: const TextStyle(
        color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12))),
  );
}

class _RouteChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  const _RouteChip({required this.label, required this.color,
    required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: selected ? color.withAlpha(30) : const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? color : const Color(0xFFE5E7EB),
          width: selected ? 2 : 1),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 10, height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(
          fontSize: 13, fontWeight: FontWeight.w700,
          color: selected ? color : AppColors.textPrimary)),
        if (selected) ...[
          const SizedBox(width: 4),
          Icon(Icons.check_rounded, size: 14, color: color),
        ],
      ]),
    ),
  );
}

class _RoutePill extends StatelessWidget {
  final Color color;
  final String label;
  const _RoutePill({required this.color, required this.label});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color.withAlpha(26),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withAlpha(100)),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 7, height: 7,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 5),
      Text(label, style: TextStyle(
        fontSize: 10, fontWeight: FontWeight.w700, color: color)),
    ]),
  );
}

class _PulsingDot extends StatefulWidget {
  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}
class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
  late final Animation<double> _anim = Tween(begin: 0.35, end: 1.0)
      .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  @override void dispose() { _ctrl.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _anim,
    child: Container(width: 8, height: 8,
      decoration: const BoxDecoration(
        color: Color(0xFF22C55E), shape: BoxShape.circle)),
  );
}
