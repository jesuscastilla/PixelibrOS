package io.pixelibr.core;

import android.app.Activity;
import android.os.Bundle;
import android.widget.TextView;

/**
 * PixelibrOS Core: esqueleto de la app de control (copia en el arbol para
 * Soong; la fuente canonica esta en app/).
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
