package io.pixelibr.core;

import android.app.Activity;
import android.os.Bundle;
import android.widget.TextView;

/**
 * PixelibrOS Core v0.1: esqueleto de la app de control.
 * La version final orquestara los perfiles de escritorio (desktop/freeform,
 * taskbar, overlays) via APIs de plataforma (GSI LineageOS) o Shizuku
 * (repack de la GSI de Google).
 */
public class MainActivity extends Activity {
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        TextView tv = new TextView(this);
        tv.setText("PixelibrOS Core v0.1\n\nGestion del escritorio: proximamente.");
        tv.setPadding(48, 48, 48, 48);
        setContentView(tv);
    }
}
