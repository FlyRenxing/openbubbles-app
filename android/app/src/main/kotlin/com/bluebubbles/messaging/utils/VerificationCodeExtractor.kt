package com.bluebubbles.messaging.utils

import android.content.Context
import java.util.Locale

/**
 * Extracts one-time verification codes (OTP / 验证码) from incoming messages
 * and resolves the active app locale for Android native notifications.
 */
object VerificationCodeExtractor {
    private val urlPattern = Regex("""https?://\S+|www\.\S+""", RegexOption.IGNORE_CASE)

    // Google G-123456 format
    private val googlePrefixPattern = Regex("""\bG-(\d{6})\b""")

    // Chinese OTP keyword immediately before code
    private val zhStrongBeforePattern = Regex(
        """(?:验证码|校验码|动态码|动态密码|确认码|安全码|登录码|注册码|随机码|认证码|短信码|口令|授权码|激活码|一次性密码|一次性验证码)[\s:：为是,，()（）【】\[\]「」"'`\-]{0,12}(?<!\d)(\d{4,8}|\d{3}-\d{3})(?!\d)"""
    )

    // Chinese OTP keyword within the same clause before code
    private val zhClauseBeforePattern = Regex(
        """(?:验证码|校验码|动态码|动态密码|确认码|安全码|登录码|认证码|口令)[^，。！？；,.!?\n\d]{0,16}(?<!\d)(\d{4,8}|\d{3}-\d{3})(?!\d)"""
    )

    // Code before Chinese OTP keyword (e.g. "123456 是您的登录验证码")
    private val zhAfterPattern = Regex(
        """(?<!\d)(\d{4,8}|\d{3}-\d{3})(?!\d)[\s,，()（）【】\[\]「」"']{0,8}(?:是|为)?(?:您|你)?的?[^，。！？；,.!?\n]{0,10}(?:验证码|校验码|动态码|动态密码|确认码|安全码|登录码|认证码)"""
    )

    // Non-OTP "code" phrases to ignore in English
    private val enNonOtpCodePattern = Regex(
        """(?i)\b(?:zip|postal|area|country|promo|discount|coupon|error|status|exit|qr|bar|color|source|invite|referral)\s+code\b"""
    )

    // English OTP keyword before code (e.g. "Your Apple Account code is: 123456")
    private val enBeforePattern = Regex(
        """(?i)(?:verification\s*code|security\s*code|login\s*code|sign[- ]?in\s*code|auth(?:entication)?\s*code|confirm(?:ation)?\s*code|one[- ]?time\s*(?:code|passcode|password|pin)|apple\s*(?:id|account)\s*(?:verification\s*)?code|2fa\s*code|passcode|\botp\b|\bpin\b|\bcode\b)[^0-9\n]{0,20}(?<!\d)(\d{4,8}|\d{3}[-\s]\d{3})(?!\d)"""
    )

    // Code before English OTP keyword (e.g. "123456 is your Instagram code", "Use 123-456 as your 2FA code")
    private val enAfterPattern = Regex(
        """(?i)(?<!\d)(\d{4,8}|\d{3}-\d{3})(?!\d)\s+(?:is\s+your|is\s+the|as\s+your|as\s+the)\s+(?:[A-Za-z0-9'\-]+\s+){0,3}(?:verification|security|login|sign[- ]?in|auth(?:entication)?|confirm(?:ation)?|one[- ]?time|apple\s*(?:id|account)|2fa)?\s*(?:code|passcode|otp|pin)\b"""
    )

    fun extract(rawText: String?): String? {
        if (rawText.isNullOrBlank()) return null

        // Remove URLs so digits inside links are never matched as OTP codes
        val cleaned = urlPattern.replace(rawText, " ")

        googlePrefixPattern.find(cleaned)?.groupValues?.getOrNull(1)?.let {
            return normalize(it)
        }

        zhStrongBeforePattern.find(cleaned)?.groupValues?.getOrNull(1)?.let {
            return normalize(it)
        }

        zhAfterPattern.find(cleaned)?.groupValues?.getOrNull(1)?.let {
            return normalize(it)
        }

        zhClauseBeforePattern.find(cleaned)?.groupValues?.getOrNull(1)?.let {
            return normalize(it)
        }

        val cleanedForEn = enNonOtpCodePattern.replace(cleaned, " ")

        enAfterPattern.find(cleanedForEn)?.groupValues?.getOrNull(1)?.let {
            return normalize(it)
        }

        enBeforePattern.find(cleanedForEn)?.groupValues?.getOrNull(1)?.let {
            return normalize(it)
        }

        return null
    }

    private fun normalize(raw: String): String? {
        val digits = raw.replace("-", "").replace(" ", "")
        return if (digits.length in 4..8 && digits.all { it.isDigit() }) digits else null
    }

    fun isChineseLocale(context: Context): Boolean {
        return try {
            val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            when (prefs.getString("flutter.openbubbles_app_locale", "system")) {
                "zh_CN" -> true
                "en_US" -> false
                else -> Locale.getDefault().language.equals("zh", ignoreCase = true)
            }
        } catch (_: Exception) {
            Locale.getDefault().language.equals("zh", ignoreCase = true)
        }
    }
}
