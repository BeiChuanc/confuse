(() => {
    if (globalThis.reserveClickGeometryInstalled_confuse) return;
    globalThis.reserveClickGeometryInstalled_confuse = true;

    const canvasSelector_confuse = ".faster-view.gridView canvas[role='faster']";
    const clickSignal_confuse = "apptools-reserve-click-confuse-v2";
    const selectionSignal_confuse = "apptools-reserve-selection-confuse";
    const layoutByCanvas_confuse = new WeakMap();
    const canvasContext_confuse = CanvasRenderingContext2D.prototype;
    const originalFillText_confuse = canvasContext_confuse.fillText;
    const originalClearRect_confuse = canvasContext_confuse.clearRect;
    const observedWidgets_confuse = new WeakSet();
    let pointerDown_confuse = null;

    /**
     * 返回飞书协作成员在中文界面中的显示名。参数为成员信息，未提供姓名时返回空字符串。
     */
    function displayName_confuse(member_confuse) {
        return [member_confuse?.cn_name, member_confuse?.display_name, member_confuse?.user_name, member_confuse?.en_name, member_confuse?.name]
            .find(value_confuse => typeof value_confuse === "string" && value_confuse.trim())?.trim() || "";
    }

    /**
     * 返回当前浏览器账号的飞书显示名。账号信息尚未加载时返回空字符串。
     */
    function localDisplayName_confuse() {
        const store_confuse = globalThis.bitableStore;
        const base_confuse = store_confuse?.base;
        const ids_confuse = [base_confuse?.getCurrentUserId?.(), store_confuse?.getCurrentUserId?.(),
            base_confuse?.getCollaboratorId?.(), globalThis.User?.user_id, globalThis.User?.id];
        for (const id_confuse of ids_confuse) {
            if (!id_confuse) continue;
            const name_confuse = displayName_confuse(base_confuse?.getUserItemById?.(id_confuse));
            if (name_confuse) return name_confuse;
        }
        return displayName_confuse(globalThis.User);
    }

    /**
     * 判断指定飞书记录是否属于视图的账号储备分组。参数为当前视图和记录编号。
     * 缺少分组或无法确认记录状态时返回 false。
     */
    function isReserveRecord_confuse(view_confuse, recordID_confuse) {
        const group_confuse = view_confuse?.getGroupFields?.()?.[0];
        const domainGroup_confuse = group_confuse?.field || group_confuse;
        if ((group_confuse?.getName?.() ?? domainGroup_confuse?.name) !== "进度") return false;
        const table_confuse = view_confuse.getTable?.() || view_confuse.table;
        const fieldID_confuse = group_confuse.getId?.() || group_confuse.id;
        const key_confuse = view_confuse.getGroupKeyMetaByRecordId?.(recordID_confuse)?.[0]?.groupKey
            ?? view_confuse.getGroupKeyMapByRecordId?.(recordID_confuse)?.[0]?.groupKey
            ?? table_confuse?.getCellGroupKey?.(recordID_confuse, fieldID_confuse);
        if (key_confuse && group_confuse.findOptionById?.(key_confuse)?.name === "账号储备") return true;
        const value_confuse = table_confuse?.getCellValue?.(recordID_confuse, fieldID_confuse);
        return typeof domainGroup_confuse.cellValueToString === "function"
            && domainGroup_confuse.cellValueToString(value_confuse) === "账号储备";
    }

    /**
     * 订阅飞书网格已经收到的协作选区。相同快照的重绘不重复发信号，新同步的选区立即转发。
     * 当前表格尚未初始化或接口不可用时返回。
     */
    function observeReserveSelections_confuse() {
        const renderer_confuse = globalThis.renderer;
        const widget_confuse = renderer_confuse?.getActiveWidget?.()
            || renderer_confuse?.activeBitableWidget?.getGridWidget?.();
        if (typeof widget_confuse?.updateCursor !== "function" || !widget_confuse.source
            || observedWidgets_confuse.has(widget_confuse)) return;

        let previous_confuse = new Map();
        let previousView_confuse = "";
        const original_confuse = widget_confuse.updateCursor;

        /** 读取一次协作快照，返回本轮选区映射并在需要时发送新增或变化的选区。 */
        function collect_confuse(cursors_confuse, baseline_confuse) {
            const url_confuse = new URLSearchParams(location.search);
            const tableID_confuse = url_confuse.get("table");
            const viewID_confuse = url_confuse.get("view");
            const viewKey_confuse = tableID_confuse + ":" + viewID_confuse;
            const emit_confuse = !baseline_confuse && previousView_confuse === viewKey_confuse;
            const view_confuse = widget_confuse.source.businessView || renderer_confuse.getActiveView?.();
            const next_confuse = new Map();
            for (const [id_confuse, cursor_confuse] of Object.entries(cursors_confuse || {})) {
                const position_confuse = cursor_confuse?.cursorInfo;
                const recordID_confuse = position_confuse?.record_id;
                const fieldID_confuse = position_confuse?.field_id;
                if (position_confuse?.table_id !== tableID_confuse || position_confuse?.view_id !== viewID_confuse
                    || !recordID_confuse || !fieldID_confuse) continue;
                const key_confuse = recordID_confuse + ":" + fieldID_confuse + ":" + (position_confuse.time ?? "");
                const name_confuse = displayName_confuse(cursor_confuse.memberInfo);
                if (name_confuse) next_confuse.set(id_confuse, key_confuse);
                if (emit_confuse && name_confuse && previous_confuse.get(id_confuse) !== key_confuse
                    && isReserveRecord_confuse(view_confuse, recordID_confuse)) {
                    document.dispatchEvent(new CustomEvent(selectionSignal_confuse, { detail: name_confuse }));
                }
            }
            previousView_confuse = viewKey_confuse;
            return next_confuse;
        }

        previous_confuse = collect_confuse(widget_confuse._userMap, true);
        /** 保留网格原有选区处理和返回值，随后转发已确认的储备区事件。 */
        widget_confuse.updateCursor = function (cursors_confuse) {
            const result_confuse = Reflect.apply(original_confuse, this, arguments);
            try {
                previous_confuse = collect_confuse(cursors_confuse, false);
            } catch (_error_confuse) {
                // 飞书更新数据结构时保留网格自身的选区处理。
            }
            return result_confuse;
        };
        observedWidgets_confuse.add(widget_confuse);
    }

    addEventListener("load", observeReserveSelections_confuse, { once: true });
    observeReserveSelections_confuse();
    // 定时检查飞书视图是否换了网格实例，通知由选区回调直接派发。
    setInterval(observeReserveSelections_confuse, 500);

    /**
     * 返回当前可见的首条储备记录的行头坐标。没有完成绘制或首行不可见时返回空值。
     * 供账号读取流程定位详情入口，只返回坐标。
     */
    globalThis.firstReserveRowPoint_confuse = function () {
        const canvas_confuse = document.querySelector(canvasSelector_confuse);
        const frame_confuse = layoutByCanvas_confuse.get(canvas_confuse);
        if (!frame_confuse || frame_confuse.width_confuse !== canvas_confuse.width
            || frame_confuse.height_confuse !== canvas_confuse.height) return null;
        const rect_confuse = canvas_confuse.getBoundingClientRect();
        if (!rect_confuse.height || !rect_confuse.width) return null;
        const groups_confuse = [...frame_confuse.groups_confuse].sort(([a_confuse], [b_confuse]) => a_confuse - b_confuse);
        if (!groups_confuse[0]?.[1]) return null;
        const top_confuse = groups_confuse[0][0];
        const limit_confuse = groups_confuse[1]?.[0] ?? frame_confuse.height_confuse;
        let first_confuse = limit_confuse;
        for (const row_confuse of frame_confuse.rows_confuse) {
            if (row_confuse > top_confuse && row_confuse < first_confuse) first_confuse = row_confuse;
        }
        if (first_confuse === limit_confuse) return null;
        return {
            x_confuse: rect_confuse.x + 44,
            y_confuse: rect_confuse.y + first_confuse * rect_confuse.height / canvas_confuse.height + 12
        };
    };

    /**
     * 记录 Canvas 当前帧的分组标题位置和行号位置。业务单元格内容不保留。
     * 参数为绘制的文本和坐标。返回原绘制方法的结果，保留原方法的异常行为。
     */
    canvasContext_confuse.fillText = function (value_confuse, x_confuse, y_confuse) {
        const result_confuse = Reflect.apply(originalFillText_confuse, this, arguments);
        if (typeof value_confuse !== "string" || x_confuse > 28 || y_confuse < 0 || y_confuse > 32) return result_confuse;
        const matrix_confuse = this.getTransform();
        if (matrix_confuse.a <= 0 || matrix_confuse.d <= 0 || matrix_confuse.b || matrix_confuse.c) return result_confuse;
        const left_confuse = matrix_confuse.a * x_confuse + matrix_confuse.e;
        const gridX_confuse = left_confuse / matrix_confuse.a;
        if (gridX_confuse < 18 || gridX_confuse > 62 || !this.canvas.matches?.(canvasSelector_confuse)) return result_confuse;
        const label_confuse = value_confuse.replace(/[\u200B-\u200D\uFEFF]/g, "").trim();
        const group_confuse = gridX_confuse >= 50 && /^500\s+14px\s/.test(this.font);
        const row_confuse = gridX_confuse < 47 && /^13px\s/.test(this.font) && /^[1-9][0-9]{0,6}$/.test(label_confuse);
        if (!group_confuse && !row_confuse) return result_confuse;

        let frame_confuse = layoutByCanvas_confuse.get(this.canvas);
        if (!frame_confuse || frame_confuse.width_confuse !== this.canvas.width || frame_confuse.height_confuse !== this.canvas.height) {
            frame_confuse = {
                width_confuse: this.canvas.width, height_confuse: this.canvas.height,
                groups_confuse: new Map(), rows_confuse: new Set()
            };
            layoutByCanvas_confuse.set(this.canvas, frame_confuse);
        }
        const top_confuse = Math.round(matrix_confuse.f - 8 * matrix_confuse.d);
        if (group_confuse) frame_confuse.groups_confuse.set(top_confuse, label_confuse === "账号储备");
        if (row_confuse) frame_confuse.rows_confuse.add(top_confuse);
        return result_confuse;
    };

    /**
     * 擦除被重绘区域覆盖的位置标记。参数为 Canvas 清除范围，返回原方法的结果。
     */
    canvasContext_confuse.clearRect = function (x_confuse, y_confuse, width_confuse, height_confuse) {
        const result_confuse = Reflect.apply(originalClearRect_confuse, this, arguments);
        const frame_confuse = layoutByCanvas_confuse.get(this.canvas);
        if (!frame_confuse) return result_confuse;
        const matrix_confuse = this.getTransform();
        const left_confuse = matrix_confuse.a * x_confuse + matrix_confuse.e;
        const right_confuse = left_confuse + matrix_confuse.a * width_confuse;
        if (left_confuse > 54 * matrix_confuse.a || right_confuse < 18 * matrix_confuse.a) return result_confuse;
        const top_confuse = matrix_confuse.d * y_confuse + matrix_confuse.f;
        const bottom_confuse = top_confuse + matrix_confuse.d * height_confuse;
        const covers_confuse = marker_confuse => marker_confuse + 8 * matrix_confuse.d >= top_confuse
            && marker_confuse + 8 * matrix_confuse.d < bottom_confuse;
        for (const marker_confuse of frame_confuse.groups_confuse.keys()) {
            if (covers_confuse(marker_confuse)) frame_confuse.groups_confuse.delete(marker_confuse);
        }
        for (const marker_confuse of frame_confuse.rows_confuse) {
            if (covers_confuse(marker_confuse)) frame_confuse.rows_confuse.delete(marker_confuse);
        }
        return result_confuse;
    };

    /**
     * 按点击时的可见布局判断位置。参数是指针事件，属于已识别的储备分组才返回 Canvas。
     */
    function reserveCanvasAtClick_confuse(event_confuse) {
        const grid_confuse = event_confuse.target.closest?.(".faster-view.gridView");
        const canvas_confuse = grid_confuse?.querySelector(canvasSelector_confuse);
        const frame_confuse = layoutByCanvas_confuse.get(canvas_confuse);
        if (!frame_confuse || frame_confuse.width_confuse !== canvas_confuse.width
            || frame_confuse.height_confuse !== canvas_confuse.height) return null;
        if (event_confuse.target !== canvas_confuse && !event_confuse.target.closest(".faster-dom-over-layer")) return null;

        const rect_confuse = canvas_confuse.getBoundingClientRect();
        if (!rect_confuse.width || !rect_confuse.height) return null;
        const scale_confuse = canvas_confuse.height / rect_confuse.height;
        const body_confuse = grid_confuse.querySelector(".faster-dom-over-layer > div")?.getBoundingClientRect();
        if (!body_confuse || event_confuse.clientY < body_confuse.top || event_confuse.clientY >= body_confuse.bottom
            || event_confuse.clientX < rect_confuse.left || event_confuse.clientX >= rect_confuse.right - 12) return null;
        const y_confuse = (event_confuse.clientY - rect_confuse.top) * scale_confuse;
        let groupTop_confuse = -Infinity;
        let isReserve_confuse = false;
        for (const [top_confuse, reserve_confuse] of frame_confuse.groups_confuse) {
            if (top_confuse <= y_confuse && top_confuse > groupTop_confuse) {
                groupTop_confuse = top_confuse;
                isReserve_confuse = reserve_confuse;
            }
        }
        if (!isReserve_confuse) return null;
        if (y_confuse < groupTop_confuse + 30 * scale_confuse) return canvas_confuse;

        let rowTop_confuse = groupTop_confuse;
        let nextRow_confuse = Infinity;
        for (const top_confuse of frame_confuse.rows_confuse) {
            if (top_confuse <= y_confuse) rowTop_confuse = Math.max(rowTop_confuse, top_confuse);
            else nextRow_confuse = Math.min(nextRow_confuse, top_confuse);
        }
        if (rowTop_confuse === groupTop_confuse) return null;
        return y_confuse < (Number.isFinite(nextRow_confuse) ? nextRow_confuse : rowTop_confuse + 32 * scale_confuse)
            ? canvas_confuse : null;
    }

    document.addEventListener("pointerdown", event_confuse => {
        pointerDown_confuse = null;
        if (globalThis.reserveAutomationActive_confuse || !event_confuse.isTrusted || event_confuse.button !== 0) return;
        const canvas_confuse = reserveCanvasAtClick_confuse(event_confuse);
        if (canvas_confuse) pointerDown_confuse = {
            canvas_confuse, x_confuse: event_confuse.clientX, y_confuse: event_confuse.clientY
        };
    }, { capture: true, passive: true });

    document.addEventListener("click", event_confuse => {
        const pressed_confuse = pointerDown_confuse;
        pointerDown_confuse = null;
        if (globalThis.reserveAutomationActive_confuse || !event_confuse.isTrusted || event_confuse.button !== 0 || !pressed_confuse
            || !pressed_confuse.canvas_confuse.isConnected || event_confuse.detail === 0
            || Math.hypot(event_confuse.clientX - pressed_confuse.x_confuse, event_confuse.clientY - pressed_confuse.y_confuse) > 6) return;
        document.dispatchEvent(new CustomEvent(clickSignal_confuse, { detail: localDisplayName_confuse() }));
    }, { capture: true, passive: true });
})();
