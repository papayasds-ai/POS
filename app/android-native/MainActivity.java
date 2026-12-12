package com.restaurant.pos;

import com.getcapacitor.BridgeActivity;
import com.restaurant.pos.OneDriveAuthPlugin;

public class MainActivity extends BridgeActivity {
    @Override
    public void onCreate(android.os.Bundle savedInstanceState) {
        registerPlugin(OneDriveAuthPlugin.class);
        super.onCreate(savedInstanceState);
    }
}
