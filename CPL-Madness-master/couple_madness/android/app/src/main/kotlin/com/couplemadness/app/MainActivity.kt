package com.couplemadness.app

import android.Manifest
import android.content.pm.PackageManager
import android.provider.ContactsContract
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val CONTACTS_CHANNEL = "com.couplemadness.app/contacts"
        private const val CONTACTS_PERMISSION_CODE = 4201
    }

    private var pendingContactsResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CONTACTS_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "getPhoneContacts") {
                    handleGetPhoneContacts(result)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun handleGetPhoneContacts(result: MethodChannel.Result) {
        if (checkSelfPermission(Manifest.permission.READ_CONTACTS) == PackageManager.PERMISSION_GRANTED) {
            fetchPhoneContactsAsync(result)
            return
        }
        pendingContactsResult?.error("CANCELLED", "Superseded by a new request", null)
        pendingContactsResult = result
        requestPermissions(arrayOf(Manifest.permission.READ_CONTACTS), CONTACTS_PERMISSION_CODE)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == CONTACTS_PERMISSION_CODE) {
            val pending = pendingContactsResult
            pendingContactsResult = null
            if (pending != null) {
                if (grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                    fetchPhoneContactsAsync(pending)
                } else {
                    pending.error("PERMISSION_DENIED", "Contacts permission denied", null)
                }
            }
        }
    }

    private fun isPhoneOnlyLabel(label: String, normPhone: String): Boolean {
        val trimmed = label.trim()
        if (trimmed.isEmpty()) return true
        val normLabel = trimmed.replace(Regex("[^0-9+]"), "")
        if (normLabel.isNotEmpty() && normLabel == normPhone) return true
        val hasLetter = trimmed.any { it.isLetter() }
        return !hasLetter && trimmed.any { it.isDigit() }
    }

    private fun fetchPhoneContactsAsync(result: MethodChannel.Result) {
        Thread {
            try {
                // 1. Read explicit StructuredName entries (saved human names) keyed by CONTACT_ID
                val structuredNames = HashMap<Long, String>()
                val nameProjection = arrayOf(
                    ContactsContract.Data.CONTACT_ID,
                    ContactsContract.CommonDataKinds.StructuredName.DISPLAY_NAME,
                    ContactsContract.CommonDataKinds.StructuredName.GIVEN_NAME,
                    ContactsContract.CommonDataKinds.StructuredName.FAMILY_NAME
                )
                contentResolver.query(
                    ContactsContract.Data.CONTENT_URI,
                    nameProjection,
                    "${ContactsContract.Data.MIMETYPE} = ?",
                    arrayOf(ContactsContract.CommonDataKinds.StructuredName.CONTENT_ITEM_TYPE),
                    null
                )?.use { cursor ->
                    val cidIdx = cursor.getColumnIndex(ContactsContract.Data.CONTACT_ID)
                    val dispIdx = cursor.getColumnIndex(ContactsContract.CommonDataKinds.StructuredName.DISPLAY_NAME)
                    val givenIdx = cursor.getColumnIndex(ContactsContract.CommonDataKinds.StructuredName.GIVEN_NAME)
                    val familyIdx = cursor.getColumnIndex(ContactsContract.CommonDataKinds.StructuredName.FAMILY_NAME)
                    while (cursor.moveToNext()) {
                        if (cidIdx < 0) continue
                        val cid = cursor.getLong(cidIdx)
                        val disp = if (dispIdx >= 0) cursor.getString(dispIdx)?.trim() ?: "" else ""
                        val given = if (givenIdx >= 0) cursor.getString(givenIdx)?.trim() ?: "" else ""
                        val family = if (familyIdx >= 0) cursor.getString(familyIdx)?.trim() ?: "" else ""
                        val full = "$given $family".trim()
                        val best = if (disp.isNotEmpty()) disp else full
                        if (best.isNotEmpty() && !structuredNames.containsKey(cid)) {
                            structuredNames[cid] = best
                        }
                    }
                }

                // 2. Read aggregate Contacts display names keyed by CONTACT_ID
                val contactDisplayNames = HashMap<Long, String>()
                contentResolver.query(
                    ContactsContract.Contacts.CONTENT_URI,
                    arrayOf(
                        ContactsContract.Contacts._ID,
                        ContactsContract.Contacts.DISPLAY_NAME_PRIMARY
                    ),
                    "${ContactsContract.Contacts.HAS_PHONE_NUMBER} > 0",
                    null,
                    null
                )?.use { cursor ->
                    val idIdx = cursor.getColumnIndex(ContactsContract.Contacts._ID)
                    val nameIdx = cursor.getColumnIndex(ContactsContract.Contacts.DISPLAY_NAME_PRIMARY)
                    while (cursor.moveToNext()) {
                        if (idIdx < 0) continue
                        val cid = cursor.getLong(idIdx)
                        val name = if (nameIdx >= 0) cursor.getString(nameIdx)?.trim() ?: "" else ""
                        if (name.isNotEmpty() && !contactDisplayNames.containsKey(cid)) {
                            contactDisplayNames[cid] = name
                        }
                    }
                }

                // 3. Read Phone numbers and pair each with its resolved contact name
                val namedList = ArrayList<HashMap<String, String>>()
                val seen = HashSet<String>()
                val nonPhoneRegex = Regex("[^0-9+]")
                contentResolver.query(
                    ContactsContract.CommonDataKinds.Phone.CONTENT_URI,
                    arrayOf(
                        ContactsContract.CommonDataKinds.Phone.CONTACT_ID,
                        ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME_PRIMARY,
                        ContactsContract.CommonDataKinds.Phone.NUMBER
                    ),
                    null,
                    null,
                    null
                )?.use { cursor ->
                    val cidIdx = cursor.getColumnIndex(ContactsContract.CommonDataKinds.Phone.CONTACT_ID)
                    val rowNameIdx = cursor.getColumnIndex(ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME_PRIMARY)
                    val phoneIdx = cursor.getColumnIndex(ContactsContract.CommonDataKinds.Phone.NUMBER)
                    while (cursor.moveToNext()) {
                        val phone = if (phoneIdx >= 0) cursor.getString(phoneIdx)?.trim() ?: "" else ""
                        if (phone.isEmpty()) continue
                        val normPhone = phone.replace(nonPhoneRegex, "")
                        if (normPhone.isEmpty()) continue

                        val cid = if (cidIdx >= 0) cursor.getLong(cidIdx) else -1L
                        val sName = if (cid >= 0) structuredNames[cid] ?: "" else ""
                        val cName = if (cid >= 0) contactDisplayNames[cid] ?: "" else ""
                        val rName = if (rowNameIdx >= 0) cursor.getString(rowNameIdx)?.trim() ?: "" else ""

                        val resolvedName = listOf(sName, cName, rName).firstOrNull { candidate ->
                            !isPhoneOnlyLabel(candidate, normPhone)
                        } ?: continue

                        val dedupeKey = "${resolvedName.lowercase()}|$normPhone"
                        if (seen.add(dedupeKey)) {
                            val item = HashMap<String, String>(2)
                            item["name"] = resolvedName
                            item["phone"] = phone
                            namedList.add(item)
                        }
                    }
                }

                namedList.sortWith(
                    compareBy<HashMap<String, String>>(
                        { !(it["name"]?.firstOrNull()?.isLetter() ?: false) },
                        { it["name"]?.lowercase() ?: "" }
                    )
                )
                runOnUiThread { result.success(namedList) }
            } catch (e: Exception) {
                runOnUiThread { result.error("QUERY_FAILED", e.message, null) }
            }
        }.start()
    }
}
