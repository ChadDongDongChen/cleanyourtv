package com.gathin.tvhome;

import android.app.Activity;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.os.Bundle;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;

/**
 * Source picker for firmware with no TvInputManager (Philips 70PUF7295/T3, HiSilicon V810): the TV's own
 * com.xmic.sourcechangeservice switches inputs, called with event_type=1 and the E_INPUT_SOURCE_* name of
 * the port. Reached from the Inputs pill (source_panel_service) and from Home's menu.
 */
public final class SourceSwitchActivity extends Activity {
    private static final String SVC_PKG = "com.xmic.sourcechangeservice";
    private static final String SVC_CLS = "com.xmic.sourcechangeservice.SourceChangeService";
    private static final String SVC_ACTION = "com.xmic.sourcechangeservice.SourceChangeService";

    private static final String[] LABELS = {"HDMI 1", "HDMI 2", "HDMI 3", "HDMI 4"};
    private static final String[] SOURCES = {"E_INPUT_SOURCE_HDMI", "E_INPUT_SOURCE_HDMI2",
            "E_INPUT_SOURCE_HDMI3", "E_INPUT_SOURCE_HDMI4"};

    @Override
    protected void attachBaseContext(Context base) {
        super.attachBaseContext(LauncherLocale.wrap(base));
    }

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().setBackgroundDrawable(new android.graphics.drawable.ColorDrawable(Color.parseColor("#1A1226")));

        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setGravity(Gravity.CENTER);
        root.setBackgroundColor(Color.parseColor("#1A1226"));

        LinearLayout card = new LinearLayout(this);
        card.setOrientation(LinearLayout.VERTICAL);
        GradientDrawable cardBg = new GradientDrawable();
        cardBg.setColor(Color.parseColor("#2B1E3A"));
        cardBg.setCornerRadius(dp(26));
        cardBg.setStroke(dp(2), Color.parseColor("#4CC9A8FF"));
        card.setBackground(cardBg);
        int pad = dp(18);
        card.setPadding(pad, dp(16), pad, dp(16));

        TextView title = new TextView(this);
        title.setText(R.string.sources);
        title.setTextColor(Color.WHITE);
        title.setTextSize(TypedValue.COMPLEX_UNIT_SP, 26f);
        title.setTypeface(Typeface.DEFAULT_BOLD);
        title.setPadding(dp(10), 0, dp(10), dp(12));
        card.addView(title);

        for (int i = 0; i < LABELS.length; i++) {
            card.addView(row(LABELS[i], SOURCES[i], i == 0));
        }
        card.addView(row(getString(R.string.back_to_home), null, false));

        LinearLayout.LayoutParams cardParams =
                new LinearLayout.LayoutParams(dp(340), ViewGroup.LayoutParams.WRAP_CONTENT);
        root.addView(card, cardParams);
        setContentView(root);
    }

    private TextView row(String label, final String source, boolean requestFocus) {
        TextView v = new TextView(this);
        v.setText(label);
        v.setTextColor(Color.WHITE);
        v.setTextSize(TypedValue.COMPLEX_UNIT_SP, 20f);
        v.setGravity(Gravity.CENTER_VERTICAL);
        v.setPadding(dp(22), 0, dp(22), 0);
        v.setBackgroundResource(R.drawable.settings_choice_bg);
        v.setFocusable(true);
        v.setClickable(true);
        LinearLayout.LayoutParams p =
                new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, dp(56));
        p.bottomMargin = dp(8);
        v.setLayoutParams(p);
        v.setOnClickListener(view -> {
            if (source == null) {
                finish();
                return;
            }
            switchTo(source);
        });
        if (requestFocus) v.requestFocus();
        return v;
    }

    /** The vendor service reads event_type=1 (handleSwitchSource) plus the source name and isgotolauncher. */
    private void switchTo(String source) {
        Intent i = new Intent(SVC_ACTION);
        i.setComponent(new ComponentName(SVC_PKG, SVC_CLS));
        i.putExtra("event_type", 1);
        i.putExtra("source", source);
        i.putExtra("isgotolauncher", "false");
        try {
            startService(i);
            Toast.makeText(this, getString(R.string.switching_source), Toast.LENGTH_SHORT).show();
            finish();
        } catch (Exception e) {
            Toast.makeText(this, R.string.not_available, Toast.LENGTH_SHORT).show();
        }
    }

    private int dp(int value) {
        return (int) TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, value,
                getResources().getDisplayMetrics());
    }
}
