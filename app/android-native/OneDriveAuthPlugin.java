package com.restaurant.pos;

import android.app.Activity;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.content.pm.Signature;
import android.util.Base64;

import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;
import com.microsoft.identity.client.AcquireTokenParameters;
import com.microsoft.identity.client.AcquireTokenSilentParameters;
import com.microsoft.identity.client.AuthenticationCallback;
import com.microsoft.identity.client.IAccount;
import com.microsoft.identity.client.IAuthenticationResult;
import com.microsoft.identity.client.IMultipleAccountPublicClientApplication;
import com.microsoft.identity.client.IPublicClientApplication;
import com.microsoft.identity.client.PublicClientApplication;
import com.microsoft.identity.client.Prompt;
import com.microsoft.identity.client.SilentAuthenticationCallback;
import com.microsoft.identity.client.exception.MsalException;

import java.security.MessageDigest;
import java.util.Arrays;
import java.util.List;

@CapacitorPlugin(name = "OneDriveAuth")
public class OneDriveAuthPlugin extends Plugin {
    private static final String TAG = "OneDriveAuth";
    private IMultipleAccountPublicClientApplication application;
    private boolean initializing;

    // Signing-key hash this build must be registered with in Azure (the redirect URI in msal_config.json).
    private static final String EXPECTED_SIGNATURE_HASH = "r5OwWa3tFLl2cPhEO3GaAlLFGhU=";

    // SHA-1 of the signing certificate, base64: the same value the msauth:// redirect URI uses.
    private String signatureHash() {
        try {
            PackageInfo info = getContext().getPackageManager()
                .getPackageInfo(getContext().getPackageName(), PackageManager.GET_SIGNATURES);
            Signature[] signatures = info.signatures;
            if (signatures == null || signatures.length == 0) return "unknown";
            byte[] digest = MessageDigest.getInstance("SHA-1").digest(signatures[0].toByteArray());
            return Base64.encodeToString(digest, Base64.NO_WRAP);
        } catch (Exception e) {
            return "unknown";
        }
    }

    private String describe(String message, MsalException error) {
        String code = error == null ? "" : error.getErrorCode();
        String text = message + (error != null && error.getMessage() != null ? " " + error.getMessage() : "");
        if (code != null && !code.isEmpty()) text += " (code: " + code + ")";
        String hash = signatureHash();
        if (!EXPECTED_SIGNATURE_HASH.equals(hash)) {
            text += " This phone's signing hash is " + hash + " but the app is set up for " + EXPECTED_SIGNATURE_HASH + ".";
        }
        return text;
    }

    private synchronized void ensureApplication(PluginCall call, Runnable ready) {
        if (application != null) { ready.run(); return; }
        if (initializing) {
            call.reject("Microsoft sign-in is still initializing. Please try again shortly.");
            return;
        }
        initializing = true;
        PublicClientApplication.createMultipleAccountPublicClientApplication(
            getContext(), R.raw.msal_config,
            new IPublicClientApplication.IMultipleAccountApplicationCreatedListener() {
                @Override public void onCreated(IMultipleAccountPublicClientApplication app) {
                    synchronized (OneDriveAuthPlugin.this) {
                        application = app;
                        initializing = false;
                    }
                    ready.run();
                }
                @Override public void onError(MsalException error) {
                    synchronized (OneDriveAuthPlugin.this) { initializing = false; }
                    call.reject(describe("Microsoft sign-in setup failed:", error), error);
                }
            }
        );
    }

    @PluginMethod
    public void acquireToken(PluginCall call) {
        List<String> scopes = Arrays.asList("Files.ReadWrite.AppFolder");
        final List<String> requestedScopes = scopes;
        final boolean interactive = call.getBoolean("interactive", false);
        ensureApplication(call, () -> acquire(call, requestedScopes, interactive));
    }

    private void acquire(PluginCall call, List<String> scopes, boolean interactive) {
        application.getAccounts(new IPublicClientApplication.LoadAccountsCallback() {
            @Override public void onTaskCompleted(List<IAccount> accounts) {
                if (accounts == null || accounts.isEmpty()) {
                    if (interactive) showSignIn(call, scopes);
                    else call.reject("No signed-in account. Connect OneDrive to continue.");
                    return;
                }
                if (accounts.size() > 1 && interactive) {
                    showSignIn(call, scopes);
                    return;
                }
                IAccount account = accounts.get(0);
                String authority = account.getAuthority();
                AcquireTokenSilentParameters silent = new AcquireTokenSilentParameters.Builder()
                    .forAccount(account)
                    .fromAuthority(authority)
                    .withScopes(scopes)
                    .withCallback(new SilentAuthenticationCallback() {
                        @Override public void onSuccess(IAuthenticationResult result) { resolve(call, result); }
                        @Override public void onError(MsalException error) {
                            if (interactive) showSignIn(call, scopes);
                            else call.reject(describe("Silent Microsoft sign-in failed:", error), error);
                        }
                    }).build();
                application.acquireTokenSilentAsync(silent);
            }
            @Override public void onError(MsalException error) {
                if (interactive) showSignIn(call, scopes);
                else call.reject(describe("Could not read the signed-in Microsoft account:", error), error);
            }
        });
    }

    private void showSignIn(PluginCall call, List<String> scopes) {
        Activity activity = getActivity();
        if (activity == null) { call.reject("The POS activity is not available to start Microsoft sign-in."); return; }
        AcquireTokenParameters parameters = new AcquireTokenParameters.Builder()
            .startAuthorizationFromActivity(activity)
            .withScopes(scopes)
            .withPrompt(Prompt.SELECT_ACCOUNT)
            .withCallback(new AuthenticationCallback() {
                @Override public void onSuccess(IAuthenticationResult result) { resolve(call, result); }
                @Override public void onError(MsalException error) { call.reject(describe("Microsoft sign-in failed:", error), error); }
                @Override public void onCancel() { call.reject("Microsoft sign-in was cancelled."); }
            }).build();
        application.acquireToken(parameters);
    }

    private void resolve(PluginCall call, IAuthenticationResult result) {
        JSObject response = new JSObject();
        response.put("accessToken", result.getAccessToken());
        IAccount account = result.getAccount();
        if (account != null) {
            response.put("username", account.getUsername());
            response.put("name", account.getUsername());
        }
        call.resolve(response);
    }

    @PluginMethod
    public void signOut(PluginCall call) {
        ensureApplication(call, () -> application.getAccounts(new IPublicClientApplication.LoadAccountsCallback() {
            @Override public void onTaskCompleted(List<IAccount> accounts) {
                if (accounts == null || accounts.isEmpty()) { call.resolve(); return; }
                application.removeAccount(accounts.get(0), new IMultipleAccountPublicClientApplication.RemoveAccountCallback() {
                    @Override public void onRemoved() { call.resolve(); }
                    @Override public void onError(MsalException error) { call.reject(describe("Could not disconnect Microsoft account:", error), error); }
                });
            }
            @Override public void onError(MsalException error) { call.reject(describe("Could not read Microsoft account:", error), error); }
        }));
    }
}
