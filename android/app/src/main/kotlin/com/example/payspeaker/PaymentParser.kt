package com.example.payspeaker

data class ParsedPayment(
    val payerName: String,
    val method: String,
    val amount: Double,
)

object PaymentParser {
    private val packages = mapOf(
        "com.bcp.innovacxion.yapeapp" to "YP",
        "com.bcp.bank.bcp" to "BCP",
        "com.bcp.bank.bcpapp" to "BCP",
        "pe.com.interbank.mobilebanking" to "IB",
        "pe.com.interbank.mobile" to "IB",
        "com.bbva.mobilepe" to "BB",
        "com.bbva.bbvacontigo.pe" to "BB",
        "com.bbva.walletpe" to "BB",
        "pe.com.scotiabank.blpm.android.client" to "PL",
        "pe.com.scotiabank.android" to "PL",
        "com.banbif.mobilebanking" to "PL",
    )

    private val blockedNames = setOf(
        "pago", "yape", "plin", "abono", "cliente", "usuario", "transferencia",
        "confirmacion", "confirmación", "notificacion", "notificación",
        "seguridad", "movimiento", "un cliente", "un pago",
    )

    private val outgoing = Regex(
        """yapeaste|plineaste|enviaste|transferiste|pagaste\s+a|env[ií]o\s+(exitoso|realizado)|transferencia\s+enviada""",
        RegexOption.IGNORE_CASE,
    )

    private val amountRegex = Regex(
        """(?:s/\s*|pen\s*)(\d{1,6}(?:[.,]\d{1,2})?)|(\d{1,6}(?:[.,]\d{1,2})?)\s*soles?""",
        RegexOption.IGNORE_CASE,
    )

    private val genericTitle = Regex(
        """confirmaci[oó]n\s+de\s+pago|pago\s+recibido|notificaci[oó]n|nuevo\s+(?:pago|movimiento)|abono\s+recibido|^yape$|^plin$""",
        RegexOption.IGNORE_CASE,
    )

    private val namePatterns = listOf(
        Regex("""([\p{L}][\p{L}*.''’\-]{0,40}(?:\s+[\p{L}*.''’\-]+){0,6})\s+te\s+envi[oó]""", RegexOption.IGNORE_CASE),
        Regex("""([\p{L}][\p{L}*. ]{1,50}?)\s+te\s+yap(?:e?[oó]|i[oó])""", RegexOption.IGNORE_CASE),
        Regex("""recibiste\s+(?:un\s+)?(?:yape|plin|abono|pago|transferencia)\s+de\s+([\p{L}*. ]{2,50}?)(?:\s+por|\s+de\s+s|\s*$)""", RegexOption.IGNORE_CASE),
        Regex("""recibiste\s+s/\s*\d[\d.,]*\s+de\s+([\p{L}*. ]{2,50}?)(?:\.|,|el\s+c[oó]d|$)""", RegexOption.IGNORE_CASE),
        Regex("""has\s+recibido.{0,40}?\s+de\s+([\p{L}*. ]{2,50}?)(?:\.|,|el\s+c[oó]d|$)""", RegexOption.IGNORE_CASE),
        Regex("""(?:yape|plin)\s+de\s+([\p{L}*. ]{2,50}?)\s+por""", RegexOption.IGNORE_CASE),
        Regex("""te\s+lleg[oó]\s+(?:un\s+)?(?:plin|yape|pago)\s+de\s+([\p{L}*. ]{2,50})""", RegexOption.IGNORE_CASE),
        Regex("""(?:abono|pago)\s+de\s+([\p{L}*. ]{2,50}?)\s+por""", RegexOption.IGNORE_CASE),
        Regex("""\bde\s+([\p{L}][\p{L}*. ]{1,50}?)\s+por\s+s\s*/""", RegexOption.IGNORE_CASE),
        Regex("""\bde:\s*([\p{L}*. ]{2,50}?)(?:\n|$|\s+s/)""", RegexOption.IGNORE_CASE),
    )

    fun isWatched(packageName: String): Boolean {
        val lower = packageName.lowercase()
        return packages.containsKey(packageName) || lower.contains("yape") || lower.contains("plin")
    }

    fun parse(packageName: String, title: String, body: String): ParsedPayment? {
        val raw = normalize("$title\n$body")
        if (raw.isEmpty()) return null
        if (outgoing.containsMatchIn(raw)) return null

        val amount = parseAmount(raw) ?: return null
        if (amount <= 0) return null

        val method = methodFor(packageName, raw)
        val searchable = stripNoise(raw)
        val name = parseName(searchable) ?: parseName(raw) ?: if (isPlausibleName(title)) cleanName(title) else "un cliente"
        return ParsedPayment(payerName = name, method = method, amount = amount)
    }

    private fun methodFor(packageName: String, text: String): String {
        if (Regex("""\bplin\b""", RegexOption.IGNORE_CASE).containsMatchIn(text)) return "PL"
        if (Regex("""\byape""", RegexOption.IGNORE_CASE).containsMatchIn(text)) return "YP"
        return packages[packageName] ?: "YP"
    }

    private fun parseAmount(text: String): Double? {
        val match = amountRegex.find(text) ?: return null
        val raw = (match.groups[1]?.value ?: match.groups[2]?.value ?: "").replace(',', '.')
        return raw.toDoubleOrNull()
    }

    private fun parseName(text: String): String? {
        for (pattern in namePatterns) {
            val value = pattern.find(text)?.groupValues?.getOrNull(1) ?: continue
            val cleaned = cleanName(value)
            if (isPlausibleName(cleaned)) return cleaned
        }
        return null
    }

    private fun normalize(value: String): String {
        return value
            .replace('\u00a0', ' ')
            .replace(Regex("""<[^>]+>"""), " ")
            .replace(Regex("""el\s+c[oó]d(?:igo|\.)?\s+de\s+seguridad\s+es[:\s]*\d{3}""", RegexOption.IGNORE_CASE), " ")
            .replace(Regex("""\s+"""), " ")
            .trim()
    }

    private fun stripNoise(value: String): String {
        return value
            .replace(Regex("""confirmaci[oó]n\s+de\s+pago[:.\s\-]*""", RegexOption.IGNORE_CASE), " ")
            .replace(Regex("""\s+"""), " ")
            .trim()
    }

    private fun cleanName(value: String): String {
        return value.replace(Regex("""[¡!¿?:]"""), "").replace(Regex("""\s+"""), " ").trim()
    }

    private fun isPlausibleName(value: String): Boolean {
        val cleaned = cleanName(value)
        if (cleaned.length < 3) return false
        val lower = cleaned.lowercase()
        if (blockedNames.contains(lower)) return false
        if (looksLikeBrand(cleaned) || genericTitle.containsMatchIn(cleaned)) return false
        if (Regex("""\d""").containsMatchIn(cleaned)) return false
        if (lower.contains("soles") || lower.contains("seguridad")) return false
        return true
    }

    private fun looksLikeBrand(value: String): Boolean {
        val lower = value.lowercase()
        return listOf("yape", "plin", "bcp", "interbank", "bbva", "scotiabank", "payspeaker")
            .any { lower.contains(it) }
    }
}
