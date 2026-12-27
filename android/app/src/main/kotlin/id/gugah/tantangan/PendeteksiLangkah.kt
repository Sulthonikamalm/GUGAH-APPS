package id.gugah.tantangan

/**
 * Mengenali langkah dari akselerometer, untuk HP tanpa sensor langkah atau tanpa izinnya.
 * Menerima [SaringanGerak.tegak], supaya satu langkah tidak terhitung naik dan turun.
 */
class PendeteksiLangkah : PengenalPuncak(batas = 1.3f, batasReda = 0.8f)
