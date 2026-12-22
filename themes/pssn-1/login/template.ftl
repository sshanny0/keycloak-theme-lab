<#import "field.ftl" as field>
<#import "footer.ftl" as loginFooter>
<#import "theme-resources.ftl" as themeResourceTags>
<#macro username>
  <#assign label>
    <#if !realm.loginWithEmailAllowed>${msg("username")}<#elseif !realm.registrationEmailAsUsername>${msg("usernameOrEmail")}<#else>${msg("email")}</#if>
  </#assign>
  <@field.group name="username" label=label>
    <div class="${properties.kcInputGroup}">
      <div class="${properties.kcInputGroupItemClass} ${properties.kcFill}">
        <span class="${properties.kcInputClass} ${properties.kcFormReadOnlyClass}">
          <input id="kc-attempted-username" value="${auth.attemptedUsername}" readonly>
        </span>
      </div>
      <div class="${properties.kcInputGroupItemClass}">
        <button id="reset-login" class="${properties.kcFormPasswordVisibilityButtonClass} kc-login-tooltip" type="button" 
              aria-label="${msg('restartLoginTooltip')}" onclick="location.href='${url.loginRestartFlowUrl}'">
            <i class="fa-sync-alt fas" aria-hidden="true"></i>
            <span class="kc-tooltip-text">${msg("restartLoginTooltip")}</span>
        </button>
      </div>
    </div>
  </@field.group>
</#macro>

<#macro registrationLayout bodyClass="" displayInfo=false displayMessage=true displayRequiredFields=false>
<!DOCTYPE html>
<html class="${properties.kcHtmlClass!}" lang="${lang}"<#if realm.internationalizationEnabled> dir="${(locale.rtl)?then('rtl','ltr')}"</#if>>

<head>
    <meta charset="utf-8">
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
    <meta name="color-scheme" content="light${darkMode?then(' dark', '')}">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <#if properties.meta?has_content>
        <#list properties.meta?split(' ') as meta>
            <meta name="${meta?split('==')[0]}" content="${meta?split('==')[1]}"/>
        </#list>
    </#if>
    <title>${title!}</title>
    <#if themeResources?? && themeResources.favicons?has_content>
        <@themeResourceTags.renderFavicons themeResources.favicons url.resourcesPath />
    <#else>
        <link rel="icon" href="${url.resourcesPath}/img/favicon.ico" />
    </#if>
    <#if themeResources?? && themeResources.stylesCommon?has_content>
        <@themeResourceTags.renderStyles themeResources.stylesCommon url.resourcesCommonPath />
    <#elseif properties.stylesCommon?has_content>
        <#list properties.stylesCommon?split(' ') as style>
            <link href="${url.resourcesCommonPath}/${style}" rel="stylesheet" />
        </#list>
    </#if>
    <#if themeResources?? && themeResources.styles?has_content>
        <@themeResourceTags.renderStyles themeResources.styles url.resourcesPath />
    <#elseif properties.styles?has_content>
        <#list properties.styles?split(' ') as style>
            <link href="${url.resourcesPath}/${style}" rel="stylesheet" />
        </#list>
    </#if>
    <script type="importmap">
        {
            "imports": {
                "rfc4648": "${url.resourcesCommonPath}/vendor/rfc4648/rfc4648.js"
            }
        }
    </script>
    <#if darkMode>
      <script type="module" async blocking="render">
          <#outputformat "JavaScript">
          const DARK_MODE_CLASS = ${properties.kcDarkModeClass?c};
          const mediaQuery = window.matchMedia("(prefers-color-scheme: dark)");

          updateDarkMode(mediaQuery.matches);
          mediaQuery.addEventListener("change", (event) => updateDarkMode(event.matches));

          function updateDarkMode(isEnabled) {
            const { classList } = document.documentElement;

            if (isEnabled) {
              classList.add(DARK_MODE_CLASS);
            } else {
              classList.remove(DARK_MODE_CLASS);
            }
          }
          </#outputformat>
      </script>
    </#if>
    <#if themeResources?? && themeResources.scripts?has_content>
        <@themeResourceTags.renderScripts themeResources.scripts url.resourcesPath "text/javascript" />
    <#elseif properties.scripts?has_content>
        <#list properties.scripts?split(' ') as script>
            <script src="${url.resourcesPath}/${script}" type="text/javascript"></script>
        </#list>
    </#if>
    <#if scripts??>
        <#list scripts as script>
            <script src="${script}" type="text/javascript"></script>
        </#list>
    </#if>
    <script type="module" src="${url.resourcesPath}/js/passwordVisibility.js"></script>
    <script type="module" src="${url.resourcesPath}/js/pssn-login.js"></script>
    <script type="module">
        <#outputformat "JavaScript">
        import { startSessionPolling } from ${(url.resourcesPath + "/js/authChecker.js")?c};

        startSessionPolling(
            ${url.ssoLoginInOtherTabsUrl?c}
        );
        </#outputformat>
    </script>
    <script type="module">
        document.addEventListener("click", (event) => {
            const link = event.target.closest("a[data-once-link]");

            if (!link) {
                return;
            }

            if (link.getAttribute("aria-disabled") === "true") {
                event.preventDefault();
                return;
            }

            const { disabledClass } = link.dataset;

            if (disabledClass) {
                link.classList.add(...disabledClass.trim().split(/\s+/));
            }

            link.setAttribute("role", "link");
            link.setAttribute("aria-disabled", "true");
        });
    </script>
    <#if authenticationSession??>
        <script type="module">
             <#outputformat "JavaScript">
            import { checkAuthSession } from ${(url.resourcesPath + "/js/authChecker.js")?c};

            checkAuthSession(
                ${authenticationSession.authSessionIdHash?c}
            );
            </#outputformat>
        </script>
    </#if>
    <script>
      // Workaround for https://bugzilla.mozilla.org/show_bug.cgi?id=1404468
      const isFirefox = true;
    </script>
</head>

<body id="keycloak-bg" class="pssn-body ${properties.kcBodyClass!}" data-page-id="login-${pageId}">

<#-- App-initiated actions should not see warning messages about the need to complete the action -->
<#-- during login.                                                                               -->
<#if displayMessage && message?has_content && (message.type != 'warning' || !isAppInitiatedAction??)>
  <div class="pssn-toast pssn-toast--${message.type}" role="alert">
    <span class="pssn-toast__icon" aria-hidden="true">
      <#if message.type = 'success'>
        <svg fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M5 13l4 4L19 7"/></svg>
      <#elseif message.type = 'error' || message.type = 'warning'>
        <svg fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/></svg>
      <#else>
        <svg fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/></svg>
      </#if>
    </span>
    <p class="pssn-toast__message kc-feedback-text">${message.summary}</p>
    <button type="button" class="pssn-toast__close" aria-label="Close">
      <svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/></svg>
    </button>
  </div>
</#if>

<div class="pssn-card">

  <section class="pssn-hero">
    <svg class="pssn-hero__wave" viewBox="0 0 300 180" fill="none" aria-hidden="true">
      <path d="M0 0H260C245 75 185 110 120 115C65 119 25 135 0 155V0Z" fill="#a8c0ff"/>
    </svg>

    <header class="pssn-hero__brand">
      <svg class="pssn-hero__menu-icon" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" viewBox="0 0 24 24" aria-hidden="true">
        <path d="M4 6h16M4 12h16M4 18h16"/>
      </svg>
      <span>${realm.displayName!realm.name}</span>
    </header>

    <div class="pssn-hero__art">
      <img class="pssn-hero__logo" src="${url.resourcesPath}/img/logo.png" alt="Logo ${realm.displayName!realm.name}">
    </div>

    <svg class="pssn-hero__curve" viewBox="0 0 100 600" preserveAspectRatio="none" aria-hidden="true">
      <path d="M0,0 L100,0 L100,600 Z"/>
    </svg>
  </section>

  <main class="pssn-panel">
    <#if realm.internationalizationEnabled  && locale.supported?size gt 1>
    <div class="pssn-locale ${properties.kcInputClass!}">
      <select
        aria-label="${msg("languages")}"
        id="login-select-toggle"
        onchange="if (this.value) window.location.href=this.value"
      >
        <#list locale.supported?sort_by("label") as l>
          <option
            value="${l.url}"
            ${(l.languageTag == locale.currentLanguageTag)?then('selected','')}
          >
            ${l.label}
          </option>
        </#list>
      </select>
    </div>
    </#if>

    <div class="pssn-panel__inner">
      <div class="pssn-avatar">
        <svg fill="none" stroke="currentColor" stroke-width="1.8" viewBox="0 0 24 24" aria-hidden="true">
          <path stroke-linecap="round" stroke-linejoin="round" d="M12 3.5l7 3v5.2c0 4.2-2.8 7.4-7 8.8-4.2-1.4-7-4.6-7-8.8V6.5l7-3z"/>
        </svg>
        <span>Single Sign-On (SSO) Poltekssn</span>
      </div>

      <h1 class="pssn-title" id="kc-page-title"><#nested "header"></h1>
      <#if pageId == "login">
        <p class="pssn-subtitle">Silakan masuk dengan akun Anda</p>
      </#if>

      <#if !(auth?has_content && auth.showUsername() && !auth.showResetCredentials())>
          <#if displayRequiredFields>
              <div class="${properties.kcContentWrapperClass!}">
                  <div class="${properties.kcLabelWrapperClass!} subtitle">
                      <span class="${properties.kcInputHelperTextItemTextClass!}">
                        <span class="${properties.kcInputRequiredClass!}">*</span> ${msg("requiredFields")}
                      </span>
                  </div>
              </div>
          </#if>
      <#else>
          <#if displayRequiredFields>
              <div class="${properties.kcContentWrapperClass!}">
                  <div class="${properties.kcLabelWrapperClass!} subtitle">
                      <span class="${properties.kcInputHelperTextItemTextClass!}">
                        <span class="${properties.kcInputRequiredClass!}">*</span> ${msg("requiredFields")}
                      </span>
                  </div>
                  <div class="${properties.kcFormClass} ${properties.kcContentWrapperClass}">
                      <#nested "show-username">
                      <@username />
                  </div>
              </div>
          <#else>
              <div class="${properties.kcFormClass} ${properties.kcContentWrapperClass}">
                <#nested "show-username">
                <@username />
              </div>
          </#if>
      </#if>

      <#nested "form">

      <#if auth?has_content && auth.showTryAnotherWayLink()>
        <form id="kc-select-try-another-way-form" action="${url.loginAction}" method="post" novalidate="novalidate">
            <input type="hidden" name="tryAnotherWay" value="on"/>
            <a id="try-another-way" href="javascript:document.forms['kc-select-try-another-way-form'].requestSubmit()"
                class="${properties.kcButtonSecondaryClass} ${properties.kcButtonBlockClass} ${properties.kcMarginTopClass}">
                  ${msg("doTryAnotherWay")}
            </a>
        </form>
      </#if>

      <#if switchOrganizationEnabled?? && switchOrganizationEnabled>
        <form id="kc-switch-organization-form" action="${url.loginAction}" method="post" novalidate="novalidate">
            <input type="hidden" name="switchOrganization" value="true"/>
            <a id="switch-organization" href="javascript:document.forms['kc-switch-organization-form'].requestSubmit()"
                class="${properties.kcButtonSecondaryClass} ${properties.kcButtonBlockClass} ${properties.kcMarginTopClass}">
                  ${msg("doSwitchOrganization")}
            </a>
        </form>
      </#if>

      <div class="pssn-panel__footer">
        <#nested "socialProviders">

        <#if displayInfo>
          <div id="kc-info">
            <div id="kc-info-wrapper">
              <#nested "info">
            </div>
          </div>
        </#if>
      </div>

      <@loginFooter.content/>
    </div>
  </main>
</div>
</body>
</html>
</#macro>
