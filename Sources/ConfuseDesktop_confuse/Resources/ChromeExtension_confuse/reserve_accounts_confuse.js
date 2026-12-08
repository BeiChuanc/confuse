const RESERVE_CARD_CONFUSE = "#BASE_CARD_MODAL_CONTENT_FOCUS_ID";
const RESERVE_PARTICIPANT_FIELD_CONFUSE = "[...document.querySelectorAll('#BASE_CARD_MODAL_CONTENT_FOCUS_ID .card-field-editor')].find(e_confuse => e_confuse.querySelector('.bitable-card-field-label__name')?.textContent.trim() === '参与人员')";

/**
 * 判断标签页是否仍在指定的飞书表和视图。允许飞书附加其他查询参数。
 * 参数：address_confuse 为标签页地址，target_confuse 为校验后的目标链接。返回布尔值。
 */
function matchesReserveView_confuse(address_confuse, target_confuse) {
    if (!address_confuse) return false;
    const current_confuse = new URL(address_confuse);
    return !current_confuse.username && !current_confuse.password && current_confuse.origin === target_confuse.origin
        && current_confuse.pathname.replace(/\/$/, "") === target_confuse.pathname.replace(/\/$/, "")
        && ["table", "view"].every(key_confuse => current_confuse.searchParams.get(key_confuse) === target_confuse.searchParams.get(key_confuse));
}

/**
 * 复用当前 Chrome 已打开的飞书视图，读取账号或批量填写人员并推进进度。
 * 参数：task_confuse 为读取请求或已确认的批量填写请求。
 * 返回值：账号、人员选择器名单或逐条填写结果。视图无法定位时抛出错误。
 */
async function runReserveTask_confuse(task_confuse) {
    const url_confuse = new URL(task_confuse.tableLink_confuse);
    const scope_confuse = new URL(TARGET_URL_CONFUSE);
    const taskID_confuse = task_confuse.task_id_confuse;
    if (url_confuse.username || url_confuse.password || url_confuse.origin !== scope_confuse.origin
        || !/^\/(?:wiki|base)\/[A-Za-z0-9_]+\/?$/.test(url_confuse.pathname)
        || !/^tbl[A-Za-z0-9]+$/.test(url_confuse.searchParams.get("table") || "")
        || !/^vew[A-Za-z0-9]+$/.test(url_confuse.searchParams.get("view") || "")) {
        throw new Error("请打开公司工作区内的飞书表格视图。");
    }
    const cleanURL_confuse = new URL(url_confuse.pathname, url_confuse.origin);
    for (const key_confuse of ["table", "view"]) cleanURL_confuse.searchParams.set(key_confuse, url_confuse.searchParams.get(key_confuse));

    const [tabs_confuse, currentWindowTabs_confuse] = await Promise.all([
        queryTabs_confuse({ url: `${cleanURL_confuse.origin}${cleanURL_confuse.pathname.replace(/\/$/, "")}*` }),
        queryTabs_confuse({ active: true, lastFocusedWindow: true })
    ]);
    const [currentTab_confuse] = currentWindowTabs_confuse;
    const matching_confuse = tabs_confuse.filter(candidate_confuse =>
        !candidate_confuse.discarded && matchesReserveView_confuse(candidate_confuse.pendingUrl || candidate_confuse.url, cleanURL_confuse));
    const tab_confuse = matching_confuse.find(candidate_confuse => candidate_confuse.id === currentTab_confuse?.id)
        ?? matching_confuse.find(candidate_confuse => candidate_confuse.active)
        ?? matching_confuse[0];
    if (tab_confuse?.id == null) throw new Error("请在当前 Chrome 中打开指定的飞书视图，然后重试。");
    sendProgress_confuse(taskID_confuse, "正在检查已打开的飞书视图。", 0.22);

    const assign_confuse = task_confuse.command_confuse === "assign_reserve_accounts_confuse";
    if (task_confuse.command_confuse === "restore_reserve_accounts_confuse") {
        validateReserveUndo_confuse(task_confuse.undoRecords_confuse);
        sendProgress_confuse(taskID_confuse, "正在核对本批记录…", 0.30);
        const [page_confuse] = await chrome.scripting.executeScript({
            target: { tabId: tab_confuse.id }, world: "MAIN", func: runReserveGridOperation_confuse,
            args: [cleanURL_confuse.href, [], [], null, null, task_confuse.undoRecords_confuse]
        });
        if (!page_confuse?.result?.restoredIDs_confuse) {
            throw new Error(page_confuse?.result?.error_confuse || "请打开填写时使用的飞书视图，再试一次。");
        }
        return { reserveUndo_confuse: page_confuse.result };
    }
    if (assign_confuse) validateReserveAssignment_confuse(task_confuse);
    if (assign_confuse) {
        const waiting_confuse = setTimeout(() => {
            sendProgress_confuse(taskID_confuse, "正在等待飞书返回填写结果…", 0.65);
        }, 500);
        let page_confuse;
        try {
            [page_confuse] = await chrome.scripting.executeScript({
                target: { tabId: tab_confuse.id },
                world: "MAIN",
                func: runReserveGridOperation_confuse,
                args: [cleanURL_confuse.href, task_confuse.names_confuse, task_confuse.targets_confuse, task_confuse.targetCount_confuse ?? null]
            });
        } finally {
            clearTimeout(waiting_confuse);
        }
        if (!page_confuse) throw new Error("飞书视图已关闭，请重新读取。");
        if (page_confuse.result?.error_confuse) throw new Error(page_confuse.result.error_confuse);
        if (page_confuse.result?.records_confuse) return { reserveAssignment_confuse: page_confuse.result };
        task_confuse.pasteRecord_confuse = page_confuse.result?.pasteRecord_confuse;
    } else if (task_confuse.command_confuse === "read_reserve_accounts_confuse") {
        try {
            const [page_confuse] = await chrome.scripting.executeScript({
                target: { tabId: tab_confuse.id },
                world: "MAIN",
                func: runReserveGridOperation_confuse,
                args: [cleanURL_confuse.href, task_confuse.names_confuse || [], null]
            });
            if (Array.isArray(page_confuse?.result)) return { reserveRecords_confuse: page_confuse.result };
        } catch {
            // 网格暂不可读取时，使用已打开标签中的详情读取流程。
        }
    }

    const debuggee_confuse = { tabId: tab_confuse.id };
    let previousTabID_confuse = null;
    let attached_confuse = false;
    let started_confuse = false;
    let stopAutomation_confuse = false;
    try {
        await attachDebugger_confuse(debuggee_confuse);
        attached_confuse = true;
        if (!tab_confuse.active) {
            const [previousTab_confuse] = await queryTabs_confuse({ active: true, windowId: tab_confuse.windowId });
            previousTabID_confuse = previousTab_confuse?.id;
            await updateTab_confuse(tab_confuse.id, { active: true });
        }
        const target_confuse = JSON.stringify(cleanURL_confuse.href);
        const ready_confuse = `(() => {
            const requested_confuse = new URL(${target_confuse});
            return location.origin === requested_confuse.origin
                && location.pathname.replace(/\\/$/, "") === requested_confuse.pathname.replace(/\\/$/, "")
                && ["table", "view"].every(key_confuse => new URLSearchParams(location.search).get(key_confuse) === requested_confuse.searchParams.get(key_confuse))
                && document.querySelector(".faster-view canvas")?.getBoundingClientRect().height > 100;
        })()`;
        await waitForReservePage_confuse(debuggee_confuse, ready_confuse, 40000,
            "指定的飞书视图未绘制表格。请确认 Chrome 已登录并可访问该视图。");
        if (await evaluate_confuse(debuggee_confuse, `!!document.querySelector(${JSON.stringify(RESERVE_CARD_CONFUSE)})`)) {
            throw new Error("请先关闭飞书中已打开的记录详情，再重试。");
        }
        stopAutomation_confuse = true;
        await evaluate_confuse(debuggee_confuse, "globalThis.reserveAutomationActive_confuse = true");
        started_confuse = true;
        if (task_confuse.command_confuse === "read_reserve_members_confuse") {
            return { reserveMembers_confuse: await readReserveMembers_confuse(debuggee_confuse, taskID_confuse) };
        }
        if (assign_confuse) {
            return { reserveAssignment_confuse: await assignReserveGrid_confuse(debuggee_confuse, cleanURL_confuse.href, task_confuse) };
        }
        sendProgress_confuse(taskID_confuse, "正在检查「账号储备」分组…", 0.24);
        return { reserveRecords_confuse: await readReserveAccounts_confuse(debuggee_confuse, taskID_confuse, task_confuse.names_confuse || []) };
    } finally {
        if (started_confuse && !assign_confuse) await closeReserveDetail_confuse(debuggee_confuse).catch(() => {});
        if (stopAutomation_confuse) await evaluate_confuse(debuggee_confuse, "globalThis.reserveAutomationActive_confuse = false").catch(() => {});
        if (attached_confuse) await detachDebugger_confuse(debuggee_confuse);
        if (previousTabID_confuse != null) {
            const [active_confuse] = await queryTabs_confuse({ active: true, windowId: tab_confuse.windowId }).catch(() => []);
            if (active_confuse?.id === tab_confuse.id) await updateTab_confuse(previousTabID_confuse, { active: true }).catch(() => {});
        }
    }
}

/**
 * 在飞书页面中读取、填写或还原储备账号。
 * 参数为视图链接、姓名、优先记录、单批目标数、已确认身份及可选的还原记录。记录为空值时只读取账号。
 * 返回读取、粘贴准备、填写或还原结果，发生异常时返回错误。
 */
async function runReserveGridOperation_confuse(targetURL_confuse, names_confuse, targets_confuse, limit_confuse, users_confuse, undoRecords_confuse) {
    const started_confuse = performance.now();
    let rosterWaitMilliseconds_confuse = 0;
    let saveMilliseconds_confuse = 0;
    try {
        const result_confuse = await run_confuse();
        if (result_confuse?.records_confuse) {
            result_confuse.timing_confuse = {
                pageMilliseconds_confuse: performance.now() - started_confuse,
                rosterWaitMilliseconds_confuse,
                saveMilliseconds_confuse
            };
        }
        return result_confuse;
    } catch (error_confuse) {
        return { error_confuse: error_confuse.message };
    }

    /** 校验当前表格，读取账号或提交人员和进度的修改。 */
    async function run_confuse() {
        const target_confuse = new URL(targetURL_confuse);
        const tableID_confuse = target_confuse.searchParams.get("table");
        const viewID_confuse = target_confuse.searchParams.get("view");
        const renderer_confuse = globalThis.renderer;
        const view_confuse = renderer_confuse?.getActiveWidget?.()?.source?.businessView;
        const table_confuse = view_confuse?.getTable?.();

        /** 检查网页和网格仍然指向同一个目标视图。 */
        function matchesView_confuse() {
            const current_confuse = new URL(location.href);
            return current_confuse.origin === target_confuse.origin
                && current_confuse.pathname.replace(/\/$/, "") === target_confuse.pathname.replace(/\/$/, "")
                && current_confuse.searchParams.get("table") === tableID_confuse
                && current_confuse.searchParams.get("view") === viewID_confuse
                && renderer_confuse?.getActiveWidget?.()?.source?.businessView === view_confuse
                && view_confuse?.getId?.() === viewID_confuse && table_confuse?.getId?.() === tableID_confuse;
        }

        if (!matchesView_confuse()) return null;
        const groups_confuse = view_confuse.getGroupFields?.();
        const progress_confuse = groups_confuse?.[0];
        if (groups_confuse?.length !== 1 || progress_confuse?.getName?.() !== "进度") return null;
        const optionID_confuse = progress_confuse.findOptionByName?.("账号储备")?.id;
        if (!optionID_confuse) return null;

        const fieldIDs_confuse = view_confuse.getAllFields?.();
        if (!Array.isArray(fieldIDs_confuse)) return null;
        const accountFields_confuse = [];
        const memberFields_confuse = [];
        /** 将飞书文本转成用于匹配字段名及显示账号的字符串。 */
        const normalize_confuse = value_confuse => value_confuse.replace(/[\u200B-\u200D\uFEFF]/g, "").trim();
        for (const fieldID_confuse of fieldIDs_confuse) {
            const name_confuse = table_confuse.getField?.(fieldID_confuse)?.getName?.();
            if (typeof name_confuse !== "string") continue;
            const label_confuse = normalize_confuse(name_confuse);
            if (label_confuse === "开发者账号") accountFields_confuse.push(fieldID_confuse);
            if (label_confuse === "参与人员") memberFields_confuse.push(fieldID_confuse);
        }
        if (accountFields_confuse.length !== 1 || memberFields_confuse.length !== 1) return null;

        const [accountField_confuse] = accountFields_confuse;
        const [memberFieldID_confuse] = memberFields_confuse;
        const memberField_confuse = table_confuse.getField(memberFieldID_confuse);
        const selectedNames_confuse = new Set(names_confuse);
        const rosterKey_confuse = JSON.stringify([...selectedNames_confuse].sort());

        const rosterTTL_confuse = 5 * 60 * 1000;
        const rosterRefreshLead_confuse = 60 * 1000;

        /** 返回当前视图和名单对应的缓存，保留已开始的姓名解析。 */
        function cachedRoster_confuse() {
            const cache_confuse = globalThis.reserveAssignmentUsers_confuse;
            if (cache_confuse?.view_confuse === view_confuse && cache_confuse.rosterKey_confuse === rosterKey_confuse) return cache_confuse;
        }

        /**
         * 复用飞书粘贴使用的姓名解析服务。完整匹配时返回人员身份，匹配不完整时返回空值。
         * 服务不可用时返回未定义，交由现有网格粘贴流程处理。
         */
        function resolveRoster_confuse() {
            const cached_confuse = cachedRoster_confuse();
            if (cached_confuse?.pending_confuse) return cached_confuse.pending_confuse;
            if (cached_confuse?.expires_confuse > Date.now() + rosterRefreshLead_confuse) {
                return Promise.resolve(cached_confuse.users_confuse);
            }
            const provider_confuse = renderer_confuse.clipboardHelper?.bitableStore?.remoteDataProvider;
            if (typeof provider_confuse?.fetchUserInfo !== "function" || !names_confuse.length || names_confuse.length > 20
                || names_confuse.some(name_confuse => name_confuse.length > 80 || /[,，、\t\r\n]/.test(name_confuse))) {
                return Promise.resolve(undefined);
            }
            const cache_confuse = cached_confuse ?? { view_confuse, rosterKey_confuse };
            cache_confuse.pending_confuse = Promise.resolve().then(async () => {
                const { userInfo: byName_confuse } = await provider_confuse.fetchUserInfo({ query_info: names_confuse });
                const resolved_confuse = names_confuse.map(name_confuse =>
                    Object.hasOwn(byName_confuse ?? {}, name_confuse) ? byName_confuse[name_confuse] : null);
                if (resolved_confuse.some((user_confuse, index_confuse) => typeof user_confuse?.userId !== "string"
                    || !user_confuse.userId || ![user_confuse.name, user_confuse.enName]
                        .some(label_confuse => typeof label_confuse === "string" && normalize_confuse(label_confuse) === names_confuse[index_confuse]))
                    || new Set(resolved_confuse.map(user_confuse => user_confuse.userId)).size !== names_confuse.length) {
                    delete cache_confuse.users_confuse;
                    delete cache_confuse.expires_confuse;
                    return null;
                }
                cache_confuse.users_confuse = resolved_confuse;
                cache_confuse.expires_confuse = Date.now() + rosterTTL_confuse;
                return resolved_confuse;
            }).catch(() => undefined).finally(() => {
                delete cache_confuse.pending_confuse;
                if (!(cache_confuse.expires_confuse > Date.now()) && globalThis.reserveAssignmentUsers_confuse === cache_confuse) {
                    delete globalThis.reserveAssignmentUsers_confuse;
                }
            });
            globalThis.reserveAssignmentUsers_confuse = cache_confuse;
            return cache_confuse.pending_confuse;
        }

        /** 返回飞书当前分组树中账号储备的索引和状态，分组树尚未就绪时返回空值。 */
        function reserveGroup_confuse() {
            const groups_confuse = view_confuse.getGroups?.()?.groups;
            if (!groups_confuse) return null;
            const entry_confuse = Object.entries(groups_confuse).find(([, group_confuse]) => group_confuse?.groupKey === optionID_confuse);
            return { index_confuse: Number(entry_confuse?.[0]), group_confuse: entry_confuse?.[1] };
        }

        /** 读取视图的完整储备分组编号。分组或数据尚未就绪时返回空值。 */
        function reserveIDs_confuse() {
            if (!matchesView_confuse()) return null;
            const state_confuse = reserveGroup_confuse();
            if (!state_confuse) return null;
            const { group_confuse } = state_confuse;
            if (!group_confuse) return [];
            if (group_confuse.isLoaded !== true || !Number.isSafeInteger(group_confuse.count)) return null;
            const ids_confuse = view_confuse.getGroupRecordsByPath?.([optionID_confuse]);
            if (!Array.isArray(ids_confuse) || ids_confuse.length !== group_confuse.count
                || new Set(ids_confuse).size !== ids_confuse.length) return null;
            return ids_confuse;
        }

        /** 按记录编号读取已载入的账号、人员姓名和飞书身份。字段无法识别时返回空值。 */
        function record_confuse(id_confuse) {
            if (!/^rec[A-Za-z0-9]{6,}$/.test(id_confuse) || !table_confuse.hasRecordData(id_confuse)) return null;
            const people_confuse = table_confuse.getCellValue(id_confuse, memberFieldID_confuse);
            const users_confuse = people_confuse == null ? [] : people_confuse.users;
            if (!Array.isArray(users_confuse)) return null;
            const members_confuse = users_confuse.map(user_confuse => {
                const display_confuse = table_confuse.getI18nUserItemById?.(user_confuse?.userId)?.name;
                const name_confuse = display_confuse || user_confuse?.name;
                return typeof name_confuse === "string" ? normalize_confuse(name_confuse) : "";
            });
            const account_confuse = table_confuse.getStringCellValue(id_confuse, accountField_confuse);
            if (members_confuse.some(name_confuse => !name_confuse) || typeof account_confuse !== "string") return null;
            return { row_confuse: { id_confuse, account_confuse: normalize_confuse(account_confuse), members_confuse }, users_confuse };
        }

        if (targets_confuse === null) {
            const ids_confuse = reserveIDs_confuse();
            if (!ids_confuse) return null;
            const rows_confuse = [];
            for (const id_confuse of ids_confuse) {
                const value_confuse = record_confuse(id_confuse);
                if (!value_confuse) return null;
                const { row_confuse } = value_confuse;
                const { account_confuse, members_confuse } = row_confuse;
                if (account_confuse && members_confuse.every(name_confuse => selectedNames_confuse.has(name_confuse))) {
                    rows_confuse.push(row_confuse);
                }
            }
            if (rows_confuse.length) void resolveRoster_confuse();
            return rows_confuse;
        }

        const progressFieldID_confuse = progress_confuse.getId?.();
        const progressType_confuse = progress_confuse.getType?.();
        const destinationID_confuse = progress_confuse.findOptionByName?.("白包研发+审核")?.id;
        if (!progressFieldID_confuse || progressType_confuse !== 3 || !destinationID_confuse) {
            throw new Error("「进度」单选字段中缺少「白包研发+审核」，请检查飞书视图。");
        }
        if (renderer_confuse.isEditing?.() || renderer_confuse.isCardEditorOpened?.()) {
            throw new Error("请先结束飞书中正在进行的编辑，再重试。");
        }
        const operate_confuse = renderer_confuse.operate?.tableOperate;
        const fieldType_confuse = memberField_confuse?.getType?.();
        if (memberField_confuse?.getFieldUIType?.() !== "User"
            || memberField_confuse.getProperty?.()?.multiple !== true || fieldType_confuse !== 11
            || typeof operate_confuse?.setRecords !== "function") {
            throw new Error("当前飞书视图无法批量填写多选参与人员字段。");
        }

        if (undoRecords_confuse) return restore_confuse();

        const automatic_confuse = limit_confuse != null;
        const records_confuse = [];
        const failed_confuse = [];
        const data_confuse = {};
        const submitted_confuse = [];
        const snapshots_confuse = [];
        const inspected_confuse = new Set();
        const reserveState_confuse = automatic_confuse ? reserveGroup_confuse() : null;
        const activeIDs_confuse = automatic_confuse
            ? view_confuse.getGroupRecordsByPath?.([optionID_confuse])
            : reserveIDs_confuse();
        const activeSet_confuse = new Set(activeIDs_confuse || []);
        if (!automatic_confuse && !activeIDs_confuse) return null;
        if (automatic_confuse && !reserveState_confuse) return null;

        // 同一飞书视图复用已经精确匹配的身份，切换视图或名单后重新核验。
        const cache_confuse = cachedRoster_confuse();
        if (cache_confuse?.expires_confuse > Date.now()) users_confuse ??= cache_confuse.users_confuse;
        let userIDs_confuse = new Set(users_confuse?.map(user_confuse => user_confuse.userId));
        if (users_confuse && userIDs_confuse.size !== names_confuse.length) throw new Error("所选姓名对应到重复的飞书身份。");

        /** 按飞书人员编号判断当前记录是否已含完整名单。 */
        function isComplete_confuse(current_confuse) {
            return current_confuse?.users_confuse.length === userIDs_confuse.size
                && new Set(current_confuse.users_confuse.map(user_confuse => user_confuse?.userId)).size === userIDs_confuse.size
                && current_confuse.users_confuse.every(user_confuse => userIDs_confuse.has(user_confuse?.userId));
        }

        /** 按记录编号读取进度选项，记录移组后仍可校验。 */
        function progressID_confuse(id_confuse) {
            return table_confuse.getCellValue(id_confuse, progressFieldID_confuse);
        }

        /** 批量提交字段。仅在飞书确认本次提交且视图未切换时返回真，异常或超时返回假。 */
        async function saveRecords_confuse(changes_confuse) {
            if (!matchesView_confuse()) return false;
            const submittedAt_confuse = performance.now();
            let timer_confuse;
            try {
                const result_confuse = await Promise.race([
                    operate_confuse.setRecords({
                        tableId: tableID_confuse, viewId: viewID_confuse, data: changes_confuse, disableLoadRecord: true
                    }, { waitForServer: true }),
                    new Promise(resolve_confuse => { timer_confuse = setTimeout(resolve_confuse, 6000); })
                ]);
                return result_confuse?.result === 2 && matchesView_confuse();
            } catch {
                return false;
            } finally {
                saveMilliseconds_confuse += performance.now() - submittedAt_confuse;
                clearTimeout(timer_confuse);
            }
        }

        /** 仅还原与本次填写相符的记录，返回云端已确认还原的编号和逐条错误。 */
        async function restore_confuse() {
            if (renderer_confuse.isEditable?.() !== true || table_confuse.isDeniedField?.(progressFieldID_confuse)) {
                throw new Error("当前权限无法还原进度。");
            }
            const missing_confuse = undoRecords_confuse.filter(row_confuse => !table_confuse.hasRecordData(row_confuse.id_confuse));
            if (missing_confuse.length) {
                await view_confuse.searchRecordsByIds?.(missing_confuse.map(row_confuse => row_confuse.id_confuse), false);
            }
            if (!matchesView_confuse()) throw new Error("飞书已切换视图，请返回填写时的视图再试一次。");

            const changes_confuse = {};
            const pending_confuse = [];
            const restoredIDs_confuse = [];
            const failed_confuse = [];

            /** 比较人员编号集合，忽略飞书显示顺序。 */
            function sameMembers_confuse(current_confuse, expected_confuse) {
                const ids_confuse = new Set(current_confuse.map(user_confuse => user_confuse?.userId));
                return ids_confuse.size === current_confuse.length && current_confuse.length === expected_confuse.length
                    && expected_confuse.every(id_confuse => ids_confuse.has(id_confuse));
            }

            /** 按记录编号读取用于比对的人员值，记录不可读时返回空值。 */
            function readUsers_confuse(row_confuse) {
                const id_confuse = row_confuse.id_confuse;
                if (row_confuse.memberFieldID_confuse !== memberFieldID_confuse || row_confuse.progressFieldID_confuse !== progressFieldID_confuse
                    || !table_confuse.hasRecordData(id_confuse) || table_confuse.isDeniedRecord?.(id_confuse)
                    || normalize_confuse(table_confuse.getStringCellValue(id_confuse, accountField_confuse) ?? "") !== row_confuse.account_confuse) return null;
                const value_confuse = table_confuse.getCellValue(id_confuse, memberFieldID_confuse);
                return value_confuse == null ? [] : Array.isArray(value_confuse.users) ? value_confuse.users : null;
            }

            for (const row_confuse of undoRecords_confuse) {
                const { id_confuse, previousMembers_confuse, assignedMembers_confuse, previousProgress_confuse, assignedProgress_confuse } = row_confuse;
                const current_confuse = readUsers_confuse(row_confuse);
                const progress_confuse = progressID_confuse(id_confuse);
                if (current_confuse && progress_confuse === previousProgress_confuse && sameMembers_confuse(current_confuse, previousMembers_confuse)) {
                    restoredIDs_confuse.push(id_confuse);
                    continue;
                }
                const matchesProgress_confuse = progress_confuse === assignedProgress_confuse
                    || (row_confuse.pasteOnlyPossible_confuse && progress_confuse === previousProgress_confuse);
                if (!current_confuse || !matchesProgress_confuse || !sameMembers_confuse(current_confuse, assignedMembers_confuse)) {
                    failed_confuse.push({ id_confuse, message_confuse: "已跳过填写后再次变更或无法读取的记录。" });
                    continue;
                }
                if (previousProgress_confuse !== optionID_confuse
                    || (!sameMembers_confuse(current_confuse, previousMembers_confuse) && table_confuse.isDeniedField?.(memberFieldID_confuse))) {
                    failed_confuse.push({ id_confuse, message_confuse: "当前视图无法还原部分原始值。" });
                    continue;
                }
                const fields_confuse = {};
                if (progress_confuse !== previousProgress_confuse) {
                    fields_confuse[progressFieldID_confuse] = { type: progressType_confuse, value: previousProgress_confuse };
                }
                if (!sameMembers_confuse(current_confuse, previousMembers_confuse)) {
                    const byID_confuse = new Map(current_confuse.map(user_confuse => [user_confuse.userId, user_confuse]));
                    fields_confuse[memberFieldID_confuse] = { type: fieldType_confuse, value: previousMembers_confuse.length
                        ? { users: previousMembers_confuse.map(id_confuse => ({ ...byID_confuse.get(id_confuse), notify: false })) }
                        : null };
                }
                changes_confuse[id_confuse] = fields_confuse;
                pending_confuse.push(row_confuse);
            }
            const synced_confuse = pending_confuse.length > 0 && await saveRecords_confuse(changes_confuse);
            for (const row_confuse of pending_confuse) {
                const current_confuse = synced_confuse && readUsers_confuse(row_confuse);
                if (current_confuse && sameMembers_confuse(current_confuse, row_confuse.previousMembers_confuse)
                    && progressID_confuse(row_confuse.id_confuse) === row_confuse.previousProgress_confuse) {
                    restoredIDs_confuse.push(row_confuse.id_confuse);
                } else {
                    failed_confuse.push({ id_confuse: row_confuse.id_confuse, message_confuse: "飞书尚未确认这条记录的还原结果，请重试。" });
                }
            }
            return { restoredIDs_confuse, failed_confuse };
        }

        let pasteRecord_confuse;
        const progressWritable_confuse = renderer_confuse.isEditable?.() === true && !table_confuse.isDeniedField?.(progressFieldID_confuse);
        const memberWritable_confuse = !table_confuse.isDeniedField?.(memberFieldID_confuse);
        if (!progressWritable_confuse) throw new Error("当前权限无法更新飞书进度。");

        /**
         * 检查一条候选并构造待提交字段。参数为记录编号及手动选择时的账号快照。
         * 返回值为空，逐条冲突仅记入手动选择的反馈。缺少人员身份时记录选择器入口。
         */
        function inspect_confuse(id_confuse, target_confuse) {
            if (inspected_confuse.has(id_confuse) || !table_confuse.hasRecordData(id_confuse)) return;
            inspected_confuse.add(id_confuse);
            try {
                if (table_confuse.isDeniedRecord?.(id_confuse)) throw new Error("当前权限无法访问该记录。");
                const current_confuse = record_confuse(id_confuse);
                if (!current_confuse?.row_confuse.account_confuse
                    || (target_confuse && current_confuse.row_confuse.account_confuse !== target_confuse.account_confuse)) {
                    throw new Error("无法核对开发者账号，请重新读取。");
                }
                if (current_confuse.row_confuse.members_confuse.some(name_confuse => !selectedNames_confuse.has(name_confuse))
                    || (users_confuse && current_confuse.users_confuse.some(user_confuse => !userIDs_confuse.has(user_confuse?.userId)))) {
                    throw new Error("已有人员的飞书身份与所选人员不一致，已跳过。");
                }
                if (!users_confuse && new Set(current_confuse.row_confuse.members_confuse).size === selectedNames_confuse.size
                    && current_confuse.users_confuse.length === selectedNames_confuse.size) {
                    const existingIDs_confuse = new Set(current_confuse.users_confuse.map(user_confuse => user_confuse?.userId));
                    if (!existingIDs_confuse.has(undefined) && existingIDs_confuse.size === selectedNames_confuse.size) {
                        users_confuse = current_confuse.users_confuse;
                        userIDs_confuse = existingIDs_confuse;
                    }
                }
                const complete_confuse = users_confuse && isComplete_confuse(current_confuse);
                const currentProgressID_confuse = progressID_confuse(id_confuse);
                if (currentProgressID_confuse === destinationID_confuse && target_confuse
                    && current_confuse.row_confuse.members_confuse.length === selectedNames_confuse.size) {
                    if (complete_confuse) records_confuse.push(current_confuse.row_confuse);
                    return;
                }
                if (currentProgressID_confuse !== optionID_confuse || !activeSet_confuse.has(id_confuse)) {
                    throw new Error("该记录已移出当前视图的账号储备分组。");
                }
                if (!memberWritable_confuse && !complete_confuse) throw new Error("当前权限无法更新参与人员。");
                if (!users_confuse) {
                    pasteRecord_confuse = current_confuse.row_confuse;
                    return;
                }
                const fields_confuse = { [progressFieldID_confuse]: { type: progressType_confuse, value: destinationID_confuse } };
                if (!complete_confuse) {
                    const existing_confuse = new Map(current_confuse.users_confuse.map(user_confuse => [user_confuse.userId, user_confuse]));
                    fields_confuse[memberFieldID_confuse] = {
                        type: fieldType_confuse,
                        value: { users: users_confuse.map(user_confuse => ({
                            ...(existing_confuse.get(user_confuse.userId) || user_confuse), notify: false
                        })) }
                    };
                }
                data_confuse[id_confuse] = fields_confuse;
                submitted_confuse.push(id_confuse);
                snapshots_confuse.push({
                    id_confuse, account_confuse: current_confuse.row_confuse.account_confuse,
                    memberFieldID_confuse, progressFieldID_confuse,
                    previousMembers_confuse: current_confuse.users_confuse.map(user_confuse => user_confuse.userId),
                    assignedMembers_confuse: [...userIDs_confuse], previousProgress_confuse: currentProgressID_confuse,
                    assignedProgress_confuse: destinationID_confuse
                });
            } catch (error_confuse) {
                if (target_confuse) failed_confuse.push({ id_confuse, message_confuse: error_confuse.message });
            }
        }

        const batchLimit_confuse = limit_confuse ?? targets_confuse.length;
        const preferred_confuse = new Map(targets_confuse.map(row_confuse => [row_confuse.id_confuse, row_confuse]));
        for (const target_confuse of targets_confuse) {
            if (automatic_confuse && !activeSet_confuse.has(target_confuse.id_confuse)
                && table_confuse.hasRecordData(target_confuse.id_confuse)
                && progressID_confuse(target_confuse.id_confuse) === optionID_confuse) continue;
            inspect_confuse(target_confuse.id_confuse, target_confuse);
            if (pasteRecord_confuse || submitted_confuse.length >= batchLimit_confuse) break;
        }
        if (automatic_confuse && !pasteRecord_confuse) {
            for (const id_confuse of activeSet_confuse) {
                if (submitted_confuse.length >= batchLimit_confuse) break;
                inspect_confuse(id_confuse);
                if (pasteRecord_confuse) break;
            }
        }
        if (automatic_confuse && !pasteRecord_confuse && submitted_confuse.length < batchLimit_confuse) {
            // 分组按需加载时直接检查已有分页，只请求第一段尚未载入的记录。
            const { index_confuse, group_confuse } = reserveState_confuse;
            const count_confuse = group_confuse?.count;
            if (Number.isSafeInteger(index_confuse) && count_confuse > 0
                && (activeSet_confuse.size < count_confuse || [...activeSet_confuse].some(id_confuse => !inspected_confuse.has(id_confuse)))
                && typeof view_confuse.getVisibleRecordsByOffset === "function") {
                const pageSize_confuse = 100;
                let pendingPage_confuse;
                for (let offset_confuse = 0; offset_confuse < count_confuse; offset_confuse += pageSize_confuse) {
                    const size_confuse = Math.min(pageSize_confuse, count_confuse - offset_confuse);
                    const ids_confuse = view_confuse.getVisibleRecordsByOffset(offset_confuse, size_confuse, [index_confuse], false);
                    let loaded_confuse = 0;
                    for (const id_confuse of Array.isArray(ids_confuse) ? ids_confuse : []) {
                        if (!id_confuse || !table_confuse.hasRecordData(id_confuse)) continue;
                        loaded_confuse += 1;
                        activeSet_confuse.add(id_confuse);
                        inspect_confuse(id_confuse, preferred_confuse.get(id_confuse));
                        if (pasteRecord_confuse || submitted_confuse.length >= batchLimit_confuse) break;
                    }
                    if (pasteRecord_confuse || submitted_confuse.length >= batchLimit_confuse) break;
                    if (loaded_confuse < size_confuse) {
                        pendingPage_confuse = [offset_confuse, size_confuse];
                        break;
                    }
                }
                if (pendingPage_confuse) {
                    view_confuse.getVisibleRecordsByOffset(...pendingPage_confuse, [index_confuse], true);
                }
            }
        }
        if (pasteRecord_confuse) {
            const lookupStarted_confuse = performance.now();
            const resolved_confuse = await resolveRoster_confuse();
            rosterWaitMilliseconds_confuse += performance.now() - lookupStarted_confuse;
            if (!matchesView_confuse()) throw new Error("飞书已切换视图，请重新查询。");
            if (resolved_confuse === null) throw new Error("飞书无法精确识别全部参与人员，请核对姓名。");
            if (resolved_confuse) {
                // 异步解析期间协作者可能修改记录，提交前重新读取候选和原值。
                users_confuse = resolved_confuse;
                return run_confuse();
            }
            return { pasteRecord_confuse };
        }

        if (users_confuse && cache_confuse?.users_confuse !== users_confuse) {
            globalThis.reserveAssignmentUsers_confuse = {
                view_confuse, rosterKey_confuse, users_confuse, expires_confuse: Date.now() + rosterTTL_confuse
            };
        }

        /** 提交本批两列数据，等待飞书同步后逐条核对，返回本批更新数量。 */
        async function saveBatch_confuse() {
            if (!submitted_confuse.length) return 0;
            const canVerify_confuse = await saveRecords_confuse(data_confuse);
            let updated_confuse = 0;
            for (const id_confuse of submitted_confuse) {
                const saved_confuse = canVerify_confuse ? record_confuse(id_confuse) : null;
                if (isComplete_confuse(saved_confuse) && progressID_confuse(id_confuse) === destinationID_confuse) {
                    records_confuse.push(saved_confuse.row_confuse);
                    updated_confuse += 1;
                } else {
                    failed_confuse.push({ id_confuse, message_confuse: "飞书未确认人员和进度，请刷新后查看该记录。" });
                }
            }
            return updated_confuse;
        }

        const updated_confuse = await saveBatch_confuse();
        // 在当前批次确认后刷新临近过期的名单，下一批可以复用已核对的身份。
        const refresh_confuse = cachedRoster_confuse();
        if (updated_confuse && refresh_confuse?.expires_confuse <= Date.now() + rosterRefreshLead_confuse && matchesView_confuse()) {
            void resolveRoster_confuse();
        }
        return { records_confuse, failed_confuse, updated_confuse, unconfirmed_confuse: updated_confuse !== submitted_confuse.length,
            undoRecords_confuse: snapshots_confuse };
    }
}

/**
 * 关闭本次读取或填写打开的记录详情。参数为 Chrome 调试目标，返回 Promise<void>。
 * 关闭按钮不可用或页面未及时更新时，使用现有键盘退出流程。
 */
async function closeReserveDetail_confuse(debuggee_confuse) {
    const clicked_confuse = await evaluate_confuse(debuggee_confuse, `(() => {
        const button_confuse = document.querySelector("${RESERVE_CARD_CONFUSE} .bitable-card-modal-header-v2-btn-close");
        return !!button_confuse && (button_confuse.click(), true);
    })()`);
    if (clicked_confuse) {
        try {
            await waitForReservePage_confuse(debuggee_confuse, `!document.querySelector("${RESERVE_CARD_CONFUSE}")`,
                1500, "飞书记录详情未关闭。");
            return;
        } catch (_error_confuse) {
            // 继续使用键盘退出，兼容关闭按钮尚未完成挂载的情况。
        }
    }
    await closeExistingDetail_confuse(debuggee_confuse);
}

/**
 * 在页面中等待满足条件的值。参数为读取函数和毫秒超时；返回首个真值，超时返回空值。
 * 观察 DOM 更新和实际绘制，涵盖纯 Canvas 更新及输入框属性变化。
 */
function reservePageValue_confuse(read_confuse, timeout_confuse) {
    const initial_confuse = read_confuse();
    if (initial_confuse) return Promise.resolve(initial_confuse);
    return new Promise((resolve_confuse, reject_confuse) => {
        let frame_confuse;
        const observer_confuse = new MutationObserver(check_confuse);
        const timer_confuse = setTimeout(() => finish_confuse(null), timeout_confuse);

        /** 清理页面监听并返回结果，读取异常时拒绝等待。 */
        function finish_confuse(value_confuse, error_confuse) {
            observer_confuse.disconnect();
            cancelAnimationFrame(frame_confuse);
            clearTimeout(timer_confuse);
            if (error_confuse) reject_confuse(error_confuse);
            else resolve_confuse(value_confuse);
        }

        /** 检查当前页面是否满足条件，返回是否已经结束等待。 */
        function check_confuse() {
            try {
                const value_confuse = read_confuse();
                if (!value_confuse) return false;
                finish_confuse(value_confuse);
            } catch (error_confuse) {
                finish_confuse(null, error_confuse);
            }
            return true;
        }

        /** 在下一次绘制后检查页面，直到读取成功或超时。 */
        function onFrame_confuse() {
            if (!check_confuse()) frame_confuse = requestAnimationFrame(onFrame_confuse);
        }

        observer_confuse.observe(document.documentElement, { subtree: true, childList: true, attributes: true, characterData: true });
        frame_confuse = requestAnimationFrame(onFrame_confuse);
    });
}

/**
 * 在指定标签内等待表达式产生结果。参数为标签、页面表达式、毫秒超时和中文错误信息。
 * 返回就绪数据，页面断开或超时时抛出错误。
 */
async function waitForReservePage_confuse(debuggee_confuse, expression_confuse, timeout_confuse, message_confuse) {
    const result_confuse = await evaluate_confuse(debuggee_confuse,
        `(${reservePageValue_confuse.toString()})(() => (${expression_confuse}), ${timeout_confuse})`);
    if (!result_confuse) throw new Error(message_confuse);
    return result_confuse;
}

/**
 * 从表格顶部打开一条记录，并检查当前视图是否按进度分组。
 * 参数为已加载的飞书标签和是否检查分组。空表返回 true，已打开详情返回 false，定位失败时抛出错误。
 */
async function openReserveTable_confuse(debuggee_confuse, checkGrouping_confuse = true) {
    const layoutExpression_confuse = '(' + function () {
        const grid_confuse = document.querySelector(".faster-view canvas");
        const rect_confuse = grid_confuse?.getBoundingClientRect();
        const view_confuse = globalThis.renderer?.getActiveWidget?.()?.source?.businessView;
        const group_confuse = view_confuse?.getGroupFields?.()?.[0];
        const groupField_confuse = group_confuse?.getName?.() ?? group_confuse?.name;
        const label_confuse = [...document.querySelectorAll(".bitable-toolbar-btn__text span")].find(node_confuse =>
            node_confuse.textContent.trim() === "分组");
        const button_confuse = label_confuse?.getBoundingClientRect();
        return rect_confuse && {
            x_confuse: rect_confuse.x, y_confuse: rect_confuse.y, h_confuse: rect_confuse.height, groupField_confuse,
            groupButton_confuse: button_confuse?.width ? {
                x_confuse: button_confuse.x + button_confuse.width / 2, y_confuse: button_confuse.y + button_confuse.height / 2
            } : null
        };
    }.toString() + ')()';
    const layout_confuse = await waitForReservePage_confuse(debuggee_confuse, `((layout_confuse) =>
        layout_confuse?.h_confuse > 100
            && (!${checkGrouping_confuse} || layout_confuse.groupField_confuse || layout_confuse.groupButton_confuse) && layout_confuse
    )(${layoutExpression_confuse})`, 5000, "未能读取飞书表格，请确认已打开指定视图。");

    if (checkGrouping_confuse && layout_confuse.groupField_confuse && layout_confuse.groupField_confuse !== "进度") {
        throw new Error("请使用按「进度」分组的账号储备视图。");
    }
    if (checkGrouping_confuse && !layout_confuse.groupField_confuse) {
        await clickReservePoint_confuse(debuggee_confuse, layout_confuse.groupButton_confuse);
        try {
            const firstField_confuse = "document.querySelector('.bitable-group--condition-field .bitable-select-trigger__content')?.textContent.trim()";
            const field_confuse = await waitForReservePage_confuse(debuggee_confuse, firstField_confuse, 2000, "未读取到飞书分组设置。");
            if (field_confuse !== "进度") throw new Error("请使用按「进度」分组的账号储备视图。");
        } finally {
            await clickReservePoint_confuse(debuggee_confuse, layout_confuse.groupButton_confuse);
        }
    }

    // 复用标签时回到表格顶部，避免上次打开详情后停在其他分组。
    await sendCommand_confuse(debuggee_confuse, "Input.dispatchMouseEvent", {
        type: "mouseWheel", x: layout_confuse.x_confuse + 60, y: layout_confuse.y_confuse + 85,
        deltaX: 0, deltaY: -100000
    });
    const firstPoint_confuse = await evaluate_confuse(debuggee_confuse, `Promise.race([
        new Promise(resolve_confuse => requestAnimationFrame(() => requestAnimationFrame(() =>
            resolve_confuse(globalThis.firstReserveRowPoint_confuse?.() ?? null)))),
        new Promise(resolve_confuse => setTimeout(() => resolve_confuse(null), 500))
    ])`);
    const points_confuse = [112, 128, 150, 96, 178, 78, 206, 240, 280, 320, 360]
        .filter(offset_confuse => offset_confuse < layout_confuse.h_confuse - 8)
        .map(offset_confuse => ({ x_confuse: layout_confuse.x_confuse + 44, y_confuse: layout_confuse.y_confuse + offset_confuse }));
    if (firstPoint_confuse) points_confuse.unshift(firstPoint_confuse);
    for (const point_confuse of points_confuse) {
        try {
            await openSelectedRecord_confuse(debuggee_confuse, point_confuse, waitForReservePage_confuse);
            return false;
        } catch (_error_confuse) {
            await sendCommand_confuse(debuggee_confuse, "Input.dispatchKeyEvent", {
                type: "rawKeyDown", key: "Escape", code: "Escape", windowsVirtualKeyCode: 27
            });
            await sendCommand_confuse(debuggee_confuse, "Input.dispatchKeyEvent", {
                type: "keyUp", key: "Escape", code: "Escape", windowsVirtualKeyCode: 27
            });
        }
    }
    const empty_confuse = await evaluate_confuse(debuggee_confuse,
        "!![...document.querySelectorAll('.bitable-container [class*=empty]')].find(e => /^(暂无记录|暂无数据|没有符合筛选条件的记录)$/.test(e.innerText?.trim()) && e.getClientRects().length)");
    if (empty_confuse) return true;
    throw new Error("未能打开飞书记录。请确认表格视图可访问、分组已展开。");
}

/**
 * 点击浏览器中的可见坐标。参数为调试目标及横纵坐标。
 * 返回值：Promise<void>，标签关闭或调试连接失败时抛出错误。
 */
async function clickReservePoint_confuse(debuggee_confuse, point_confuse) {
    const position_confuse = { x: point_confuse.x_confuse, y: point_confuse.y_confuse };
    for (const type_confuse of ["mousePressed", "mouseReleased"]) {
        await sendCommand_confuse(debuggee_confuse, "Input.dispatchMouseEvent", {
            type: type_confuse, ...position_confuse, button: "left", clickCount: 1
        });
    }
}

/**
 * 在飞书详情中移动一条记录。参数为方向、当前记录编号、读取函数和页面等待函数。
 * 返回下一条详情或空值。切换超时时抛出错误。
 */
async function reserveNeighbor_confuse(direction_confuse, id_confuse, read_confuse, wait_confuse) {
    const button_confuse = document.querySelector(`#BASE_CARD_MODAL_CONTENT_FOCUS_ID .bitable-card-modal-header-v2-btn-${direction_confuse}`);
    if (!button_confuse || button_confuse.disabled || button_confuse.classList.contains("disabled")) return null;
    button_confuse.click();
    const result_confuse = await wait_confuse(() => {
        const row_confuse = read_confuse();
        return row_confuse?.id_confuse && row_confuse.id_confuse !== id_confuse && row_confuse;
    }, 8000);
    if (!result_confuse) throw new Error("飞书记录未完成切换，请重新读取。");
    return result_confuse;
}

/**
 * 读取当前可见详情中的记录编号和业务字段。
 * 返回值：记录数据，或详情尚未呈现完整字段时的空值。
 */
function reserveCardState_confuse() {
    const root_confuse = document.querySelector("#BASE_CARD_MODAL_CONTENT_FOCUS_ID");
    if (!root_confuse) return null;
    const normalize_confuse = value_confuse => String(value_confuse ?? "").replace(/[\u200B-\u200D\uFEFF]/g, "").trim();
    const fields_confuse = new Map([...root_confuse.querySelectorAll(".card-field-editor")].map(field_confuse => [
        normalize_confuse(field_confuse.querySelector(".bitable-card-field-label__name")?.textContent),
        field_confuse.querySelector("[class*='bitable-card-edit-cell-editor-']")
    ]));
    const group_confuse = fields_confuse.get("进度");
    const people_confuse = fields_confuse.get("参与人员");
    if (!group_confuse || !people_confuse || !fields_confuse.has("开发者账号")) return null;

    // 飞书详情的导航组件持有当前记录编号，仅读取编号，不读取任何其他组件状态。
    const pattern_confuse = /^rec[A-Za-z0-9]{6,}$/;
    let id_confuse = root_confuse.getAttribute("data-record-id");
    for (const node_confuse of [root_confuse, root_confuse.querySelector(".bitable-card-modal-header-v2"), people_confuse]) {
        if (pattern_confuse.test(id_confuse || "")) break;
        if (!node_confuse) continue;
        const fiberKey_confuse = Object.keys(node_confuse).find(key_confuse => key_confuse.startsWith("__reactFiber$") || key_confuse.startsWith("__reactInternalInstance$"));
        let fiber_confuse = node_confuse[fiberKey_confuse];
        for (let depth_confuse = 0; fiber_confuse && depth_confuse < 35; depth_confuse += 1, fiber_confuse = fiber_confuse.return) {
            const currentFiber_confuse = fiber_confuse;
            const props_confuse = [currentFiber_confuse.memoizedProps, currentFiber_confuse.alternate?.memoizedProps];
            const values_confuse = props_confuse.flatMap(value_confuse => [
                value_confuse?.recordId, value_confuse?.recordID, value_confuse?.rowId, value_confuse?.record?.id
            ]);
            id_confuse = values_confuse.find(value_confuse => typeof value_confuse === "string" && pattern_confuse.test(value_confuse));
            if (id_confuse) break;
        }
    }
    const isReserve_confuse = [...group_confuse.querySelectorAll(".b-select-value-item")].some(tag_confuse =>
        normalize_confuse(tag_confuse.querySelector(".ud__tag__content")?.innerText || tag_confuse.innerText) === "账号储备")
        || normalize_confuse(group_confuse.innerText) === "账号储备";
    if (!isReserve_confuse) return { id_confuse: id_confuse || null, isReserve_confuse };

    const accountField_confuse = fields_confuse.get("开发者账号");
    const account_confuse = normalize_confuse(accountField_confuse?.querySelector("input:not([type=hidden]), textarea")?.value
        || accountField_confuse?.innerText);
    const tags_confuse = [...people_confuse.querySelectorAll(".b-select-value-item")];
    const members_confuse = tags_confuse.map(tag_confuse => normalize_confuse(tag_confuse.querySelector(".ud__tag__content")?.innerText || tag_confuse.innerText));
    if (members_confuse.some(name_confuse => !name_confuse)) return null;
    return {
        id_confuse: id_confuse || null, account_confuse, isReserve_confuse, members_confuse
    };
}

/**
 * 读取符合所选人员的储备账号。参数为 Chrome 调试目标、任务编号和所选姓名。
 * 返回账号记录数组，浏览器视图无法加载或遍历中断时抛出错误。
 */
async function readReserveAccounts_confuse(debuggee_confuse, taskID_confuse, names_confuse) {
    if (await openReserveTable_confuse(debuggee_confuse)) return [];
    const status_confuse = "正在读取储备账号…";
    sendProgress_confuse(taskID_confuse, status_confuse, 0.35);
    const progressTimer_confuse = setInterval(() => sendProgress_confuse(taskID_confuse, status_confuse, 0.35), 15000);
    try {
        return await evaluate_confuse(debuggee_confuse,
            `(${readReserveRowsInPage_confuse.toString()})(${reserveCardState_confuse.toString()},
                ${reservePageValue_confuse.toString()}, ${reserveNeighbor_confuse.toString()}, ${JSON.stringify(names_confuse)})`);
    } finally {
        clearInterval(progressTimer_confuse);
    }
}

/**
 * 在当前详情页内连续读取储备记录，返回人员为空或已有人员均在所选名单内的账号。
 * 参数为详情读取、页面等待、翻页函数和所选姓名。详情缺失、分组不符或出现重复编号时抛出错误。
 */
async function readReserveRowsInPage_confuse(read_confuse, wait_confuse, neighbor_confuse, names_confuse) {
    const selected_confuse = new Set(names_confuse);
    let row_confuse = await wait_confuse(() => {
        const current_confuse = read_confuse();
        return current_confuse?.id_confuse && current_confuse;
    }, 8000);
    if (!row_confuse?.isReserve_confuse) throw new Error("未在表格顶部定位到账号储备分组和记录编号。");
    const visited_confuse = new Set([row_confuse.id_confuse]);
    let previous_confuse;
    while ((previous_confuse = await neighbor_confuse("prev", row_confuse.id_confuse, read_confuse, wait_confuse))) {
        if (!previous_confuse.isReserve_confuse || visited_confuse.has(previous_confuse.id_confuse)) {
            throw new Error("无法定位账号储备的第一条记录，请检查飞书分组顺序。");
        }
        visited_confuse.add(previous_confuse.id_confuse);
        row_confuse = previous_confuse;
    }
    visited_confuse.clear();
    const rows_confuse = [];
    while (row_confuse?.isReserve_confuse) {
        if (visited_confuse.has(row_confuse.id_confuse)) throw new Error("飞书记录遍历出现重复，请重新读取。");
        visited_confuse.add(row_confuse.id_confuse);
        const { id_confuse, account_confuse, members_confuse } = row_confuse;
        if (account_confuse && members_confuse.every(name_confuse => selected_confuse.has(name_confuse))) {
            rows_confuse.push({ id_confuse, account_confuse, members_confuse });
        }
        row_confuse = await neighbor_confuse("next", row_confuse.id_confuse, read_confuse, wait_confuse);
    }
    return rows_confuse;
}

/**
 * 打开当前详情的参与人员选择器。参数为 Chrome 调试目标，返回 Promise<void>。
 * 选择器不可用或无权打开时抛出错误。
 */
async function openReserveParticipantPicker_confuse(debuggee_confuse) {
    const opened_confuse = await evaluate_confuse(debuggee_confuse, `(() => {
        const field_confuse = ${RESERVE_PARTICIPANT_FIELD_CONFUSE};
        const picker_confuse = field_confuse?.querySelector('.bitable-user-editor-selector.multiple .b-select-dropdown-menu.enabled');
        if (!picker_confuse) return false;
        picker_confuse.scrollIntoView({ block: 'center' });
        picker_confuse.click();
        return true;
    })()`);
    if (!opened_confuse) throw new Error("无法打开飞书参与人员选择器，请检查字段是否可编辑。");
}

/**
 * 打开一条记录并拉取参与人员选项。参数为 Chrome 调试目标和任务编号，返回去重后的飞书显示名。
 * 读取结束或失败后关闭本次打开的选单。空表、读取超时或列表不完整时抛出错误。
 */
async function readReserveMembers_confuse(debuggee_confuse, taskID_confuse) {
    sendProgress_confuse(taskID_confuse, "正在打开飞书参与人员选择器…", 0.29);
    if (await openReserveTable_confuse(debuggee_confuse, false)) {
        throw new Error("当前视图没有记录，请使用包含记录的视图刷新参与人员。");
    }
    await openReserveParticipantPicker_confuse(debuggee_confuse);
    try {
        sendProgress_confuse(taskID_confuse, "正在拉取飞书参与人员名单…", 0.35);
        return await evaluate_confuse(debuggee_confuse, `(${readReservePickerInPage_confuse.toString()})(
            () => (${RESERVE_PARTICIPANT_FIELD_CONFUSE}), ${reservePageValue_confuse.toString()})`);
    } finally {
        await evaluate_confuse(debuggee_confuse, `(${RESERVE_PARTICIPANT_FIELD_CONFUSE})
            ?.querySelector('.bitable-card-field-label__name')?.click()`);
    }
}

/**
 * 读取飞书虚拟列表中每屏可见的姓名。参数为字段定位函数和页面等待函数，返回姓名数组。
 * 使用列表实际滚动范围，保证相邻屏有重叠。超时、列表关闭或滚动未完整呈现时抛出错误。
 */
async function readReservePickerInPage_confuse(field_confuse, wait_confuse) {
    const options_confuse = ".larkw-option-item__title__content";
    const panel_confuse = await wait_confuse(() => {
        const node_confuse = field_confuse()?.querySelector(".larkw-data-panel");
        return node_confuse?.getClientRects().length && node_confuse.querySelector(options_confuse) && node_confuse;
    }, 8000);
    if (!panel_confuse) throw new Error("飞书未返回参与人员选项。");
    const list_confuse = panel_confuse.querySelector(".larkw-data-panel__list");
    const holder_confuse = list_confuse?.querySelector(".rc-virtual-list-holder");
    const scroll_confuse = holder_confuse || list_confuse;
    if (!scroll_confuse?.clientHeight) throw new Error("无法读取飞书参与人员列表。");

    const names_confuse = new Set();
    const deadline_confuse = Date.now() + 25000;
    let previousTop_confuse = -1;
    for (;;) {
        const snapshot_confuse = await wait_confuse(() => {
            const inner_confuse = scroll_confuse.querySelector(".rc-virtual-list-holder-inner");
            const top_confuse = scroll_confuse.scrollTop;
            if (inner_confuse && scroll_confuse.scrollHeight > scroll_confuse.clientHeight) {
                const viewport_confuse = scroll_confuse.getBoundingClientRect();
                const rendered_confuse = inner_confuse.getBoundingClientRect();
                if (top_confuse <= previousTop_confuse || rendered_confuse.top > viewport_confuse.top + 1
                    || rendered_confuse.bottom < viewport_confuse.bottom - 1) return null;
            }
            const visible_confuse = Array.from(scroll_confuse.querySelectorAll(options_confuse),
                option_confuse => option_confuse.textContent.trim()).filter(Boolean);
            if (!panel_confuse.isConnected || panel_confuse.querySelector(".larkw-option-item__skeleton-avatar, [aria-busy=true]")
                || !visible_confuse.length) return null;
            return { top_confuse, visible_confuse };
        }, Math.min(2500, Math.max(1, deadline_confuse - Date.now())));
        if (!snapshot_confuse) throw new Error("飞书参与人员列表未完整加载，请重新刷新。");
        for (const name_confuse of snapshot_confuse.visible_confuse) names_confuse.add(name_confuse);
        const max_confuse = scroll_confuse.scrollHeight - scroll_confuse.clientHeight;
        if (scroll_confuse.scrollTop >= max_confuse - 1) return [...names_confuse];
        if (Date.now() >= deadline_confuse) throw new Error("加载飞书参与人员列表超时。");
        previousTop_confuse = snapshot_confuse.top_confuse;
        const step_confuse = Math.min(max_confuse - previousTop_confuse, Math.floor(scroll_confuse.clientHeight / 2));
        if (holder_confuse) {
            holder_confuse.dispatchEvent(new WheelEvent("wheel", { deltaY: step_confuse, bubbles: true, cancelable: true }));
        } else {
            scroll_confuse.scrollTop += step_confuse;
        }
    }
}

/**
 * 复用当前表格的粘贴功能填写一条记录，再批量提交对应字段。
 * 参数为调试目标、当前视图和批量任务。粘贴结果未确认时抛出错误并停止推进。
 */
async function assignReserveGrid_confuse(debuggee_confuse, url_confuse, task_confuse) {
    const { names_confuse, targets_confuse, targetCount_confuse, task_id_confuse: taskID_confuse } = task_confuse;
    const args_confuse = [url_confuse, names_confuse, targets_confuse, targetCount_confuse ?? null];
    const operation_confuse = `(${runReserveGridOperation_confuse.toString()})`;
    let record_confuse = task_confuse.pasteRecord_confuse;
    if (!record_confuse) {
        const check_confuse = await evaluate_confuse(debuggee_confuse,
            `${operation_confuse}(...${JSON.stringify(args_confuse)})`);
        if (check_confuse?.records_confuse) return check_confuse;
        if (!check_confuse?.pasteRecord_confuse) {
            throw new Error(check_confuse?.error_confuse || "无法读取飞书的账号储备分组，请检查当前视图。");
        }
        record_confuse = check_confuse.pasteRecord_confuse;
    }
    sendProgress_confuse(taskID_confuse, "正在表格内直接粘贴参与人员…", 0.35);
    const pasted_confuse = await evaluate_confuse(debuggee_confuse,
        `(${pasteReserveParticipantsInPage_confuse.toString()})(${JSON.stringify(url_confuse)},
            ${JSON.stringify(record_confuse)}, ${JSON.stringify(names_confuse)}, ${reservePageValue_confuse.toString()})`);
    if (!Array.isArray(pasted_confuse?.users_confuse)) {
        throw new Error(pasted_confuse?.error_confuse || "飞书未确认参与人员粘贴结果，请刷新查看。");
    }
    const pasteUndo_confuse = pasted_confuse.undoRecord_confuse;
    sendProgress_confuse(taskID_confuse, "正在批量填写人员并推进进度…", 0.65);
    let result_confuse;
    try {
        result_confuse = await evaluate_confuse(debuggee_confuse,
            `${operation_confuse}(...${JSON.stringify([...args_confuse, pasted_confuse.users_confuse])})`);
    } catch (error_confuse) {
        result_confuse = { error_confuse: error_confuse.message };
    }
    if (!result_confuse?.records_confuse || !result_confuse.undoRecords_confuse.some(row_confuse => row_confuse.id_confuse === pasteUndo_confuse.id_confuse)) {
        const failure_confuse = {
            id_confuse: pasteUndo_confuse.id_confuse,
            message_confuse: result_confuse?.error_confuse || "飞书未能推进已粘贴的账号，请刷新查看。"
        };
        return { records_confuse: result_confuse?.records_confuse || [], updated_confuse: result_confuse?.updated_confuse || 0,
            failed_confuse: [...(result_confuse?.failed_confuse || []), failure_confuse], unconfirmed_confuse: true,
            undoRecords_confuse: [...(result_confuse?.undoRecords_confuse || []), pasteUndo_confuse] };
    }
    const undo_confuse = result_confuse.undoRecords_confuse.find(row_confuse => row_confuse.id_confuse === pasteUndo_confuse.id_confuse);
    undo_confuse.previousMembers_confuse = pasteUndo_confuse.previousMembers_confuse;
    undo_confuse.pasteOnlyPossible_confuse = !result_confuse.records_confuse.some(row_confuse => row_confuse.id_confuse === pasteUndo_confuse.id_confuse);
    return result_confuse;
}

/**
 * 按记录编号和字段编号选中参与人员单元格，使用飞书原生粘贴。
 * 参数为视图链接、目标账号、姓名及等待函数。返回已保存的人员值及还原前的数据，校验失败时返回错误。
 */
async function pasteReserveParticipantsInPage_confuse(url_confuse, row_confuse, names_confuse, wait_confuse) {
    const targetURL_confuse = new URL(url_confuse);
    const renderer_confuse = globalThis.renderer;
    const widget_confuse = renderer_confuse?.getActiveWidget?.();
    const view_confuse = widget_confuse?.source?.businessView;
    const table_confuse = view_confuse?.getTable?.();

    /** 核对网页地址和已加载的网格、视图与表编号。 */
    function matchesView_confuse() {
        const current_confuse = new URL(location.href);
        return current_confuse.origin === targetURL_confuse.origin
            && current_confuse.pathname.replace(/\/$/, "") === targetURL_confuse.pathname.replace(/\/$/, "")
            && ["table", "view"].every(key_confuse =>
                current_confuse.searchParams.get(key_confuse) === targetURL_confuse.searchParams.get(key_confuse))
            && renderer_confuse?.getActiveWidget?.() === widget_confuse
            && widget_confuse?.source?.businessView === view_confuse
            && view_confuse?.getId?.() === targetURL_confuse.searchParams.get("view")
            && table_confuse?.getId?.() === targetURL_confuse.searchParams.get("table");
    }

    if (!matchesView_confuse()) return { error_confuse: "飞书已切换到其他视图，请重试。" };

    /** 去掉飞书渲染文本中的零宽字符和两端的空白。 */
    const normalize_confuse = value_confuse => value_confuse?.replace(/[\u200B-\u200D\uFEFF]/g, "").trim();
    const fields_confuse = view_confuse.getAllFields?.() || [];
    const memberFields_confuse = fields_confuse.filter(fieldID_confuse =>
        normalize_confuse(table_confuse.getField(fieldID_confuse)?.getName?.()) === "参与人员");
    const accountFields_confuse = fields_confuse.filter(fieldID_confuse =>
        normalize_confuse(table_confuse.getField(fieldID_confuse)?.getName?.()) === "开发者账号");
    const [memberField_confuse] = memberFields_confuse;
    const [accountField_confuse] = accountFields_confuse;
    const groups_confuse = view_confuse.getGroupFields?.();
    const progress_confuse = groups_confuse?.[0];
    const reserveID_confuse = progress_confuse?.findOptionByName?.("账号储备")?.id;
    const id_confuse = row_confuse.id_confuse;
    if (memberFields_confuse.length !== 1 || accountFields_confuse.length !== 1
        || groups_confuse?.length !== 1 || progress_confuse?.getName?.() !== "进度" || !reserveID_confuse
        || table_confuse.getCellValue(id_confuse, progress_confuse.getId()) !== reserveID_confuse) {
        return { error_confuse: "飞书记录或字段已变化，请重新查询。" };
    }
    if (!view_confuse.getVisibleFields?.()?.includes(memberField_confuse)) {
        return { error_confuse: "当前视图已隐藏「参与人员」字段，请在飞书视图中显示该字段后重试。" };
    }

    const clipboardHelper_confuse = renderer_confuse.clipboardHelper;
    if (typeof widget_confuse.setSelectionById !== "function" || typeof clipboardHelper_confuse?.paste !== "function"
        || renderer_confuse.activeBitableWidget?.getGridWidget?.() !== widget_confuse) {
        return { error_confuse: "当前飞书视图不支持直接粘贴，请切换到目标表格的网格视图。" };
    }
    if (renderer_confuse.isCardEditorOpened?.() || !clipboardHelper_confuse.isPastable?.()
        || clipboardHelper_confuse.isPasting || table_confuse.isDeniedField?.(memberField_confuse)
        || table_confuse.isDeniedRecord?.(id_confuse)) {
        return { error_confuse: "请结束当前飞书编辑并确认该记录可粘贴后重试。" };
    }

    const roster_confuse = new Set(names_confuse);
    const initialUsers_confuse = table_confuse.getCellValue(id_confuse, memberField_confuse)?.users || [];
    const previousMembers_confuse = initialUsers_confuse.map(user_confuse => user_confuse.userId);
    if (normalize_confuse(table_confuse.getStringCellValue(id_confuse, accountField_confuse)) !== row_confuse.account_confuse
        || initialUsers_confuse.some(user_confuse => !roster_confuse.has(normalize_confuse(
            table_confuse.getI18nUserItemById?.(user_confuse.userId)?.name || user_confuse.name)))) {
        return { error_confuse: "开发者账号或参与人员刚被修改，请重新查询。" };
    }

    widget_confuse.setSelectionById({ recordIds: [id_confuse], fieldId: memberField_confuse });
    const selection_confuse = widget_confuse.getSelectionInfo?.();
    if (!matchesView_confuse() || widget_confuse.getActiveRecord?.() !== id_confuse
        || widget_confuse.getActiveField?.() !== memberField_confuse
        || selection_confuse?.rowCount !== 1 || selection_confuse.colCount !== 1
        || selection_confuse.recordIds?.[0] !== id_confuse || selection_confuse.fieldIds?.[0] !== memberField_confuse) {
        return { error_confuse: "飞书未选中目标账号的参与人员单元格，请重新查询。" };
    }

    const revision_confuse = table_confuse.getRemoteRev();
    const clipboard_confuse = new DataTransfer();
    clipboard_confuse.setData("text/plain", names_confuse.join(","));
    await clipboardHelper_confuse.paste(new ClipboardEvent("paste", {
        cancelable: true, clipboardData: clipboard_confuse
    }));
    const saved_confuse = await wait_confuse(() => {
        if (!matchesView_confuse() || table_confuse.getRemoteRev() <= revision_confuse) return null;
        const users_confuse = table_confuse.getCellValue(id_confuse, memberField_confuse)?.users;
        if (!Array.isArray(users_confuse) || users_confuse.length !== roster_confuse.size
            || new Set(users_confuse.map(user_confuse => user_confuse.userId)).size !== roster_confuse.size) return null;
        const actual_confuse = new Set(users_confuse.map(user_confuse =>
            normalize_confuse(table_confuse.getI18nUserItemById?.(user_confuse.userId)?.name || user_confuse.name)));
        return actual_confuse.size === roster_confuse.size && [...actual_confuse].every(name_confuse => roster_confuse.has(name_confuse))
            && initialUsers_confuse.every(initial_confuse => users_confuse.some(user_confuse => user_confuse.userId === initial_confuse.userId))
            ? users_confuse : null;
    }, 5000);
    if (!saved_confuse) return { error_confuse: "飞书未确认粘贴的人员名单，请刷新核对后重试。" };
    return {
        users_confuse: saved_confuse,
        undoRecord_confuse: {
            id_confuse, account_confuse: row_confuse.account_confuse, memberFieldID_confuse: memberField_confuse,
            progressFieldID_confuse: progress_confuse.getId(), previousMembers_confuse,
            assignedMembers_confuse: saved_confuse.map(user_confuse => user_confuse.userId),
            previousProgress_confuse: reserveID_confuse, assignedProgress_confuse: reserveID_confuse
        }
    };
}

/**
 * 校验本机请求中的优先记录、目标数量和姓名。兼容旧版明确指定记录的请求，输入无效时抛出错误。
 */
function validateReserveAssignment_confuse(task_confuse) {
    const targets_confuse = task_confuse.targets_confuse;
    const names_confuse = task_confuse.names_confuse;
    const limit_confuse = task_confuse.targetCount_confuse;
    const invalidLimit_confuse = limit_confuse == null
        ? !targets_confuse?.length
        : !Number.isSafeInteger(limit_confuse) || limit_confuse < 1 || limit_confuse > 500;
    if (!Array.isArray(targets_confuse) || invalidLimit_confuse
        || targets_confuse.some(row_confuse => !/^rec[A-Za-z0-9]{6,}$/.test(row_confuse?.id_confuse)
            || typeof row_confuse.account_confuse !== "string" || !row_confuse.account_confuse)
        || new Set(targets_confuse.map(row_confuse => row_confuse.id_confuse)).size !== targets_confuse.length
        || !Array.isArray(names_confuse) || !names_confuse.length || names_confuse.length > 20
        || new Set(names_confuse).size !== names_confuse.length
        || names_confuse.some(name_confuse => typeof name_confuse !== "string" || !name_confuse.trim()
            || name_confuse.length > 80 || /[,，、\t\r\n]/.test(name_confuse))) {
        throw new Error("请检查目标账号数、已选账号和参与人员姓名。");
    }
}

/** 校验本机保存的还原记录数组，无效或重复的记录会导致请求报错。 */
function validateReserveUndo_confuse(rows_confuse) {
    /** 判断标识是否是有限长度的非空字符串。 */
    const validID_confuse = id_confuse => typeof id_confuse === "string" && id_confuse.length > 0 && id_confuse.length <= 128;
    /** 判断人员编号是否有限且唯一。 */
    const validUsers_confuse = values_confuse => Array.isArray(values_confuse) && values_confuse.length <= 20
        && values_confuse.every(validID_confuse) && new Set(values_confuse).size === values_confuse.length;
    if (!Array.isArray(rows_confuse) || !rows_confuse.length || rows_confuse.length > 100
        || rows_confuse.some(row_confuse => !/^rec[A-Za-z0-9]{6,}$/.test(row_confuse?.id_confuse)
            || typeof row_confuse.account_confuse !== "string" || !row_confuse.account_confuse
            || ![row_confuse.memberFieldID_confuse, row_confuse.progressFieldID_confuse, row_confuse.previousProgress_confuse,
                row_confuse.assignedProgress_confuse].every(validID_confuse)
            || !validUsers_confuse(row_confuse.previousMembers_confuse) || !validUsers_confuse(row_confuse.assignedMembers_confuse)
            || !row_confuse.previousMembers_confuse.every(id_confuse => row_confuse.assignedMembers_confuse.includes(id_confuse)))
        || new Set(rows_confuse.map(row_confuse => row_confuse.id_confuse)).size !== rows_confuse.length) {
        throw new Error("保存的批量还原记录无效。");
    }
}
