(() => {
    if (globalThis.reserveClickBridgeInstalled_confuse) return;
    globalThis.reserveClickBridgeInstalled_confuse = true;
    let trustedClick_confuse = null;

    /**
     * 记住当前表格点击。窗口捕获阶段先于分组识别的文档捕获阶段执行。
     */
    window.addEventListener("click", event_confuse => {
        trustedClick_confuse = event_confuse.isTrusted && event_confuse.button === 0 && event_confuse.detail > 0
            && event_confuse.target.closest?.(".faster-view.gridView") ? event_confuse : null;
    }, { capture: true, passive: true });

    /** 只在这次真实点击仍在派发时转发一次命中信号。 */
    document.addEventListener("apptools-reserve-click-confuse-v2", event_confuse => {
        if (!trustedClick_confuse?.eventPhase || !chrome.runtime?.id) return;
        trustedClick_confuse = null;
        const name_confuse = typeof event_confuse.detail === "string" ? event_confuse.detail : null;
        chrome.runtime.sendMessage({ event_confuse: "reserve_click_confuse", name_confuse }).catch(() => {});
    });

    /** 将飞书协作层的已识别选区变化转发给本机应用。 */
    document.addEventListener("apptools-reserve-selection-confuse", event_confuse => {
        const name_confuse = event_confuse.detail;
        if (!chrome.runtime?.id || typeof name_confuse !== "string" || !name_confuse.trim() || name_confuse.length > 120) return;
        chrome.runtime.sendMessage({ event_confuse: "reserve_click_confuse", name_confuse, selection_confuse: true }).catch(() => {});
    });
})();
