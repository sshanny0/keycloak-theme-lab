<#import "template.ftl" as layout>
<#import "social-providers.ftl" as identityProviders>
<#import "passkeys.ftl" as passkeys>
<@layout.registrationLayout displayMessage=!messagesPerField.existsError('username','password') displayInfo=realm.password && realm.registrationAllowed && !registrationDisabled??; section>
<!-- template: login.ftl -->

    <#if section = "header">
        Selamat Datang
    <#elseif section = "form">
        <#if realm.password>
            <#assign hasError = messagesPerField.existsError('username','password')>
            <form id="kc-form-login" class="pssn-form" onsubmit="login.disabled = true; return true;" action="${url.loginAction}" method="post" novalidate="novalidate">
                <#if !usernameHidden??>
                    <#assign usernameLabel><#if !realm.loginWithEmailAllowed>${msg("username")}<#elseif !realm.registrationEmailAsUsername>${msg("usernameOrEmail")}<#else>${msg("email")}</#if></#assign>
                    <div class="pssn-field">
                        <label for="username" class="pssn-sr-only">${usernameLabel}</label>
                        <input id="username" name="username" type="text" class="pssn-input"
                               value="${login.username!''}" placeholder="${usernameLabel}" autofocus
                               autocomplete="${(enableWebAuthnConditionalUI?has_content)?then('username webauthn', 'username')}"
                               aria-invalid="${hasError?c}"/>
                        <span class="pssn-field__icon" aria-hidden="true">
                            <svg fill="none" stroke="currentColor" stroke-width="1.8" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M15.75 7.5a3.75 3.75 0 11-7.5 0 3.75 3.75 0 017.5 0zM4.5 19.5a7.5 7.5 0 0115 0v.75H4.5v-.75z"/></svg>
                        </span>
                    </div>
                </#if>

                <div class="pssn-field">
                    <label for="password" class="pssn-sr-only">${msg("password")}</label>
                    <input id="password" name="password" type="password" class="pssn-input"
                           placeholder="${msg("password")}" <#if usernameHidden??>autofocus</#if>
                           autocomplete="current-password" aria-invalid="${hasError?c}"/>
                    <span class="pssn-field__icon" aria-hidden="true">
                        <svg fill="none" stroke="currentColor" stroke-width="1.8" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M16.5 10.5V6.75a4.5 4.5 0 10-9 0v3.75m-.75 11.25h10.5a2.25 2.25 0 002.25-2.25v-6.75a2.25 2.25 0 00-2.25-2.25H6.75a2.25 2.25 0 00-2.25 2.25v6.75a2.25 2.25 0 002.25 2.25z"/></svg>
                    </span>
                </div>

                <#if hasError>
                    <p id="input-error" class="pssn-field-error" aria-live="polite">
                        ${kcSanitize(messagesPerField.getFirstError('username','password'))?no_esc}
                    </p>
                </#if>

                <#if (realm.rememberMe && !usernameHidden??) || realm.resetPasswordAllowed>
                    <div class="pssn-options">
                        <#if realm.rememberMe && !usernameHidden??>
                            <label class="pssn-remember">
                                <input type="checkbox" id="rememberMe" name="rememberMe" <#if login.rememberMe??>checked</#if>>
                                <span>${msg("rememberMe")}</span>
                            </label>
                        <#else>
                            <span></span>
                        </#if>
                        <#if realm.resetPasswordAllowed>
                            <a href="${url.loginResetCredentialsUrl}" class="pssn-forgot">
                                <span class="pssn-forgot__dot" aria-hidden="true"></span>
                                <span>${msg("doForgotPassword")}</span>
                            </a>
                        </#if>
                    </div>
                </#if>

                <input type="hidden" id="id-hidden-input" name="credentialId" <#if auth.selectedCredential?has_content>value="${auth.selectedCredential}"</#if>/>

                <div class="pssn-actions">
                    <button type="submit" name="login" id="kc-login" class="pssn-button">${msg("doLogIn")}</button>
                </div>
            </form>
        </#if>
        <@passkeys.conditionalUIData />
    <#elseif section = "socialProviders" >
        <#if realm.password && social.providers?? && social.providers?has_content>
            <@identityProviders.show social=social/>
        </#if>
    <#elseif section = "info" >
        <#if realm.password && realm.registrationAllowed && !registrationDisabled??>
            <div id="kc-registration" class="pssn-register">
                <p>${msg("noAccount")}</p>
                <a href="${url.registrationUrl}">${msg("doRegister")}</a>
            </div>
        </#if>
    </#if>

</@layout.registrationLayout>
