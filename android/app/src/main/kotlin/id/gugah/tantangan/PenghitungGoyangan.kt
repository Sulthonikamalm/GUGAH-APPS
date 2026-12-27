package id.gugah.tantangan

/** Mengenali satu ayunan keras. Menerima [SaringanGerak.besar]. */
class PenghitungGoyangan : PengenalPuncak(batas = BATAS_KERAS, batasReda = 7f) {
    companion object {
        /** Gerakan sekeras ini tidak pernah terjadi saat berjalan biasa. */
        const val BATAS_KERAS = 11f
    }
}
