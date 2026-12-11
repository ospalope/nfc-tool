package com.songoku.nfctool.nfc_tool

import android.app.Activity
import android.content.Intent
import android.nfc.NfcAdapter
import android.nfc.Tag
import android.nfc.tech.Ndef
import android.os.Bundle
import android.os.Build

class NfcLaunchActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        try {
            if (intent.action != NfcAdapter.ACTION_NDEF_DISCOVERED &&
                intent.action != NfcAdapter.ACTION_TECH_DISCOVERED) return
            @Suppress("DEPRECATION")
            val tag = if (Build.VERSION.SDK_INT >= 33)
                intent.getParcelableExtra(NfcAdapter.EXTRA_TAG, Tag::class.java)
            else intent.getParcelableExtra<Tag>(NfcAdapter.EXTRA_TAG)
            if (tag == null) return
            val ndef = Ndef.get(tag)
            val records = ndef?.cachedNdefMessage?.records?.map { record ->
                mapOf("tnf" to record.tnf.toInt(), "type" to record.type,
                    "id" to record.id, "payload" to record.payload)
            } ?: emptyList()
            MainActivity.pendingNfcSnapshot = mapOf(
                "uid" to tag.id?.joinToString(":") { "%02X".format(it.toInt() and 255) },
                "technologies" to tag.techList.toList(),
                "isNdefSupported" to (ndef != null),
                "isWritable" to ndef?.isWritable,
                "maxSize" to ndef?.maxSize,
                "records" to records
            )
            startActivity(Intent(this, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                .putExtra("nfc_launch", true))
        } finally {
            finish()
        }
    }
}
