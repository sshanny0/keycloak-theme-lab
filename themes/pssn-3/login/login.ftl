<#import "template.ftl" as layout>
<#import "social-providers.ftl" as identityProviders>
<#import "passkeys.ftl" as passkeys>
<@layout.registrationLayout displayMessage=!messagesPerField.existsError('username','password') displayInfo=realm.password && realm.registrationAllowed && !registrationDisabled??; section>

    <#if section = "header">
        SINGLE SIGN-ON (SSO) POLTEKSSN
    <#elseif section = "form">
        <#if realm.password>
            <#assign hasError = messagesPerField.existsError('username','password')>
            <form id="kc-form-login" class="pssn-form" onsubmit="login.disabled = true; return true;" action="${url.loginAction}" method="post" novalidate="novalidate">
                <#if !usernameHidden??>
                    <#assign usernameLabel><#if !realm.loginWithEmailAllowed>${msg("username")}<#elseif !realm.registrationEmailAsUsername>${msg("usernameOrEmail")}<#else>email or username</#if></#assign>
                    <div class="pssn-field">
                        <span class="pssn-field__icon" aria-hidden="true">
                            <svg fill="none" stroke="currentColor" stroke-width="1.8" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M15.75 7.5a3.75 3.75 0 11-7.5 0 3.75 3.75 0 017.5 0zM4.5 19.5a7.5 7.5 0 0115 0"/></svg>
                        </span>
                        <label for="username" class="pssn-sr-only">${usernameLabel}</label>
                        <input id="username" name="username" type="text" class="pssn-input"
                               value="${login.username!''}" placeholder="email or username"
                               autocomplete="${(enableWebAuthnConditionalUI?has_content)?then('username webauthn', 'username')}"
                               aria-invalid="${hasError?c}"/>
                    </div>
                </#if>

                <div class="pssn-field">
                    <span class="pssn-field__icon" aria-hidden="true">
                        <svg fill="none" stroke="currentColor" stroke-width="1.8" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M16.5 10.5V6.75a4.5 4.5 0 10-9 0v3.75m-.75 11.25h10.5a2.25 2.25 0 002.25-2.25v-6.75a2.25 2.25 0 00-2.25-2.25H6.75a2.25 2.25 0 00-2.25 2.25v6.75a2.25 2.25 0 002.25 2.25z"/></svg>
                    </span>
                    <label for="password" class="pssn-sr-only">${msg("password")}</label>
                    <input id="password" name="password" type="password" class="pssn-input pssn-input--password"
                           placeholder="password"
                           autocomplete="current-password" aria-invalid="${hasError?c}"/>
                    <button type="button" class="pssn-eye" data-password-toggle aria-controls="password"
                            aria-label="${msg("showPassword")}"
                            data-icon-show="pssn-eye__icon" data-icon-hide="pssn-eye__icon pssn-eye__icon--visible"
                            data-label-show="${msg("showPassword")}" data-label-hide="${msg("hidePassword")}">
                        <span class="pssn-eye__icon" aria-hidden="true">
                            <svg fill="none" stroke="currentColor" stroke-width="1.8" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M2.25 12S5.75 5.25 12 5.25 21.75 12 21.75 12 18.25 18.75 12 18.75 2.25 12 2.25 12z"/><circle cx="12" cy="12" r="3"/><path class="pssn-eye__slash" stroke-linecap="round" d="M4 4l16 16"/></svg>
                        </span>
                    </button>
                </div>

                <#if hasError>
                    <p id="input-error" class="pssn-field-error" aria-live="polite">
                        ${kcSanitize(messagesPerField.getFirstError('username','password'))?no_esc}
                    </p>
                </#if>

                <div class="pssn-options">
                    <#if realm.rememberMe && !usernameHidden??>
                        <label class="pssn-remember">
                            <input type="checkbox" id="rememberMe" name="rememberMe" <#if login.rememberMe??>checked</#if>>
                            <span>Remember</span>
                        </label>
                    </#if>
                    <a href="https://wa.me/${properties.waTI}?text=${"Halo UTI, saya lupa password SSO mohon bantuannya. Terima kasih."?url("UTF-8")}" class="pssn-forgot" target="_blank" rel="noopener noreferrer">Lupa kata sandi?</a>
                </div>

                <input type="hidden" id="id-hidden-input" name="credentialId" <#if auth.selectedCredential?has_content>value="${auth.selectedCredential}"</#if>/>

                <div class="pssn-actions">
                    <button type="submit" name="login" id="kc-login" class="pssn-button">
                        MASUK
                    </button>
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
                <a href="${url.registrationUrl}">Create account</a>
            </div>
        </#if>
    </#if>

</@layout.registrationLayout>
