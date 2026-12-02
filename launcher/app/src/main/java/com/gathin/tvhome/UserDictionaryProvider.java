package com.gathin.tvhome;

import android.content.ContentProvider;
import android.content.ContentValues;
import android.database.Cursor;
import android.database.MatrixCursor;
import android.net.Uri;

/**
 * Minimal stand-in for AOSP's UserDictionaryProvider. This TV's firmware ships no provider for the
 * "user_dictionary" authority, and com.android.settings registers a ContentObserver on it in
 * SettingsActivity.onResume; without a provider that throws SecurityException and Settings (and so the
 * Wi-Fi page reached from it) dies on open. Nothing else needs the data, so queries return an empty
 * cursor with the expected columns and writes are accepted then dropped.
 */
public class UserDictionaryProvider extends ContentProvider {
    private static final String[] COLUMNS = {"_id", "word", "frequency", "locale", "appid", "shortcut"};

    @Override public boolean onCreate() { return true; }

    @Override public Cursor query(Uri uri, String[] projection, String selection,
                                  String[] selectionArgs, String sortOrder) {
        String[] cols = projection != null ? projection : COLUMNS;
        return new MatrixCursor(cols, 0);
    }

    @Override public String getType(Uri uri) { return "vnd.android.cursor.dir/vnd.android.userdictionary"; }

    @Override public Uri insert(Uri uri, ContentValues values) { return null; }

    @Override public int delete(Uri uri, String selection, String[] selectionArgs) { return 0; }

    @Override public int update(Uri uri, ContentValues values, String selection,
                               String[] selectionArgs) { return 0; }
}
