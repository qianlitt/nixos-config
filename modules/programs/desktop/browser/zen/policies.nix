{
  flake.modules.homeManager.zen-browser = let
    mkLockedAttrs = builtins.mapAttrs (_: value: {
      Value = value;
      Status = "locked";
    });
  in {
    programs.zen-browser.policies = {
      AutofillAddressEnabled = true; # 启用地址表单自动填充
      AutofillCreditCardEnabled = false; # 禁用信用卡自动填充
      DisableAppUpdate = true; # 禁用自动更新
      DisableFeedbackCommands = true; # 移除「帮助」菜单中的反馈选项
      DisableFirefoxStudies = true; # 禁止加入实验
      DisablePocket = true; # 完全移除 Pocket 集成
      DisableTelemetry = true; # 关闭所有遥测数据上报
      DontCheckDefaultBrowser = true; # 不检查是否是默认浏览器
      # NoDefaultBookmarks = true; # 不创建 Mozilla 推广书签
      OfferToSaveLogins = false; # 关闭「是否保存密码」提示
      EnableTrackingProtection = {
        Value = true;
        Locked = true;
        Cryptomining = true;
        Fingerprinting = true;
      };

      Preferences = mkLockedAttrs {
        "browser.aboutConfig.showWarning" = false; # 关闭 about:config 页面的警告提示
        "browser.tabs.warnOnClose" = false; # 关闭多个标签页时不弹确认提示
        "media.videocontrols.picture-in-picture.video-toggle.enabled" = true; # 视频上显示画中画切换按钮
        "browser.tabs.hoverPreview.enabled" = true; # 鼠标悬停标签页时显示预览缩略图
        "browser.newtabpage.activity-stream.feeds.topsites" = false; # 新标签页不显示常用网站
        "browser.topsites.contile.enabled" = false; # 禁用新标签页的赞助商/推荐内容
        "browser.translations.enable" = false; # 禁用内置网页翻译功能

        # "privacy.resistFingerprinting" = true; # 对抗浏览器指纹追踪
        # "privacy.resistFingerprinting.randomization.canvas.use_siphash" = true; # 使用 SipHash 算法对 Canvas 指纹进行随机化
        # "privacy.resistFingerprinting.randomization.daily_reset.enabled" = true; # Canvas 指纹每天重置
        # "privacy.resistFingerprinting.randomization.daily_reset.private.enabled" = true; # 隐私模式下 Canvas 指纹也每日重置
        # "privacy.resistFingerprinting.block_mozAddonManager" = true; # 阻止网站通过 mozAddonManager 检测已安装扩展
        # "privacy.resistFingerprinting.letterboxing" = true; # 隐藏真实窗口与屏幕尺寸
        # "privacy.spoof_english" = 2; # 向网站报告英语语言偏好，掩盖真实语言
        # "privacy.firstparty.isolate" = true; # 不同网站的 Cookie、缓存、存储完全隔离

        "dom.battery.enabled" = false; # 禁用 Battery API
        "network.cookie.cookieBehavior" = 5; # 绝所有第三方 Cookie，并隔离第一方 Cookie

        "gfx.webrender.all" = true; # GPU 硬件加速
        "network.http.http3.enabled" = true; # 启用 HTTP/3 (QUIC) 协议
        "network.socket.ip_addr_any.disabled" = true; # 禁用 0.0.0.0 / :: 绑定，防止某些本地服务暴露在所有网络接口上
      };
    };
  };
}
