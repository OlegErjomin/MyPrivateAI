/* GigaChat desktop agent: the transcript of the conversation.
 *
 * The page talks to the program through the WebView2 message bridge.
 * To the program:   window.chrome.webview.postMessage({method: "ready" | "ask" | "clear", ...})
 * From the program: "message" events whose data is an object; handle() below lists them.
 * Opened in a plain browser there is no bridge: then a sample conversation is shown instead,
 * so that the layout can be worked on without the agent.
 */
(function () {
    'use strict';

    // Raw HTML in the text of the model is escaped, never rendered. Every link gets target=_blank,
    // so that a click does not replace the transcript: the program opens it in the default browser.
    const md = window.markdownit({html: false, linkify: true, breaks: true});
    const renderLink = md.renderer.rules.link_open || function (tokens, idx, options, env, self) {
        return self.renderToken(tokens, idx, options);
    };
    md.renderer.rules.link_open = function (tokens, idx, options, env, self) {
        const token = tokens[idx];
        const target = token.attrIndex('target');
        if (target < 0) {
            token.attrPush(['target', '_blank']);
        } else {
            token.attrs[target][1] = '_blank';
        }
        token.attrPush(['rel', 'noopener']);
        return renderLink(tokens, idx, options, env, self);
    };

    const feed = document.getElementById('feed');
    const list = document.getElementById('messages');
    const hint = document.getElementById('hint');
    const question = document.getElementById('question');
    const send = document.getElementById('send-btn');
    const clear = document.getElementById('clear-btn');
    const jump = document.getElementById('jump-btn');
    const stateLabel = document.getElementById('state-label');
    const onecBadge = document.getElementById('onec-badge');
    const bridge = window.chrome && window.chrome.webview;

    let phase = 'connecting';   // connecting: the session is being opened; ready; dead
    let answering = false;      // a question is being answered
    let current = null;         // the answer that grows: {body, text}
    let renderQueued = false;
    let follow = true;          // the transcript scrolls along while the answer grows
    let typing = null;          // the row with the dots, from the question to the first token

    // ------------------------------------------------------------ small helpers

    function two(n) {
        return n < 10 ? '0' + n : String(n);
    }

    function clock(d) {
        return two(d.getHours()) + ':' + two(d.getMinutes());
    }

    function full(d) {
        return d.getFullYear() + '/' + two(d.getMonth() + 1) + '/' + two(d.getDate()) + ' ' +
            clock(d) + ':' + two(d.getSeconds());
    }

    function el(tag, className, text) {
        const node = document.createElement(tag);
        if (className) {
            node.className = className;
        }
        if (text != null) {
            node.textContent = text;
        }
        return node;
    }

    function stamped(text) {
        const node = el('time', null, text);
        node.title = text;
        return node;
    }

    function atBottom() {
        return feed.scrollHeight - feed.scrollTop - feed.clientHeight < 40;
    }

    function keepBottom() {
        if (follow) {
            feed.scrollTop = feed.scrollHeight;
        }
    }

    // ------------------------------------------------------------ the state of the composer

    function refresh() {
        const canSend = phase === 'ready' && !answering && question.value.trim() !== '';
        send.disabled = !canSend;
        clear.disabled = phase !== 'ready' || answering;
        question.disabled = phase !== 'ready';
        question.placeholder = phase === 'ready' ? 'Задайте вопрос…' : phase === 'dead' ? 'Сеанс не запущен' : 'Подключение…';
        stateLabel.textContent = phase === 'ready' ? (answering ? 'Идёт ответ…' : 'Готов') :
            phase === 'dead' ? 'Сеанс не запущен' : 'Подключение…';
        hint.hidden = phase !== 'ready' || list.childElementCount > 0;
    }

    function focusInput() {
        if (!question.disabled) {
            question.focus();
        }
    }

    function autosize() {
        question.style.height = 'auto';
        question.style.height = Math.min(question.scrollHeight, 200) + 'px';
    }

    function submit() {
        const text = question.value.trim();
        if (!text || phase !== 'ready' || answering) {
            return;
        }
        question.value = '';
        autosize();
        // locked at once: the user event of the program comes later, on the GUI thread
        answering = true;
        post({method: 'ask', text: text});
        refresh();
    }

    // ------------------------------------------------------------ the transcript

    function addUser(text) {
        const bubble = el('div', 'bubble');
        bubble.appendChild(el('div', 'text', text));
        bubble.appendChild(stamped(clock(new Date())));
        const row = el('div', 'row user');
        row.appendChild(bubble);
        list.appendChild(row);
        follow = true;
        feed.scrollTop = feed.scrollHeight;
    }

    function startAnswer() {
        hideTyping();
        const now = new Date();
        const time = stamped(clock(now));
        time.title = full(now);
        const head = el('div', 'head');
        head.appendChild(el('span', 'who', 'GigaChat'));
        head.appendChild(time);

        const body = el('div', 'body');
        const article = el('div', 'article');
        article.appendChild(head);
        article.appendChild(body);

        const avatar = el('div', 'avatar', 'G');
        avatar.title = 'GigaChat';
        const row = el('div', 'row assistant');
        row.appendChild(avatar);
        row.appendChild(article);
        list.appendChild(row);
        current = {body: body, head: head, text: ''};
        render();
    }

    function render() {
        if (!current) {
            return;
        }
        // while the answer grows the Markdown of everything so far is rendered again
        current.body.innerHTML = md.render(current.text) + '<span class="caret"></span>';
        decorate(current.body);
        keepBottom();
    }

    function finish() {
        hideTyping();
        if (!current) {
            return;
        }
        if (current.text) {
            current.body.innerHTML = md.render(current.text);
            decorate(current.body);
            addCopyButton(current.text, current.head);
        } else {
            current.body.appendChild(el('p', 'empty', 'Модель вернула пустой ответ'));
        }
        current = null;
        keepBottom();
    }

    // once the answer is complete it can be copied as it came from the model: a button in the
    // header of the answer
    function addCopyButton(text, head) {
        const copy = iconButton('copy', 'Скопировать ответ');
        copy.classList.add('answer-copy');
        copy.addEventListener('click', function () {
            copyText(text, copy);
        });
        head.appendChild(copy);
    }

    // the model is thinking: a row with three pulsing dots where the answer will stand. The service
    // records of the run come after it, and the first token replaces it with the answer below them
    function showTyping() {
        hideTyping();
        const dots = el('div', 'dots');
        dots.appendChild(el('span'));
        dots.appendChild(el('span'));
        dots.appendChild(el('span'));
        const row = el('div', 'row assistant typing');
        row.appendChild(el('div', 'avatar', 'G'));
        row.appendChild(dots);
        list.appendChild(row);
        typing = row;
        keepBottom();
    }

    function hideTyping() {
        if (typing) {
            list.removeChild(typing);
            typing = null;
        }
    }

    function decorate(root) {
        Array.prototype.forEach.call(root.querySelectorAll('pre'), function (pre) {
            const code = pre.querySelector('code');
            const language = code && /language-([\w-]+)/.exec(code.className);
            const bar = el('div', 'codebar');
            bar.appendChild(el('span', 'lang', language ? language[1] : ''));
            const copy = iconButton('copy', 'Копировать');
            copy.addEventListener('click', function () {
                copyText(code ? code.textContent : pre.textContent, copy);
            });
            bar.appendChild(copy);
            pre.appendChild(bar);
        });
    }

    // a copy button is an icon whose meaning stands in the tooltip; after a click the tick or the
    // cross takes the place of the icon for a moment, and the tooltip says the same
    const icons = {
        copy: '<rect x="8" y="8" width="12" height="12" rx="2"/><path d="M16 8V6a2 2 0 0 0-2-2H6a2 2 0 0 0-2 2v8a2 2 0 0 0 2 2h2"/>',
        check: '<path d="M20 6L9 17l-5-5"/>',
        cross: '<path d="M18 6L6 18M6 6l12 12"/>'
    };

    function iconButton(icon, label) {
        const button = el('button', 'copy');
        button.type = 'button';
        button.setAttribute('data-label', label);
        setIcon(button, icons[icon]);
        setLabel(button, label);
        return button;
    }

    function setIcon(button, shape) {
        button.innerHTML = '<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor"' +
            ' stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' + shape + '</svg>';
    }

    // the tooltip of the button, and the same text for a screen reader
    function setLabel(button, label) {
        button.title = label;
        button.setAttribute('aria-label', label);
    }

    function copyText(text, button) {
        const area = el('textarea', 'offscreen');
        area.value = text;
        document.body.appendChild(area);
        area.select();
        let copied = false;
        try {
            copied = document.execCommand('copy');
        } catch (e) {
            copied = false;
        }
        document.body.removeChild(area);
        const result = copied ? 'Скопировано' : 'Не удалось скопировать';
        button.classList.toggle('failed', !copied);
        setIcon(button, copied ? icons.check : icons.cross);
        setLabel(button, result);
        setTimeout(function () {
            button.classList.remove('failed');
            setIcon(button, icons.copy);
            setLabel(button, button.getAttribute('data-label'));
        }, 1500);
    }

    function levelOf(text) {
        if (/^warn:/.test(text)) {
            return 'warn';
        }
        if (/^error:/.test(text)) {
            return 'error';
        }
        if (/^1C:/.test(text)) {
            return 'onec';
        }
        return 'info';
    }

    // a service record, shaped like the line the console agent prints
    function addLine(stamp, text) {
        const level = levelOf(text);
        const record = el('div', 'rec ' + level);
        if (stamp) {
            record.appendChild(stamped(/(\d\d:\d\d:\d\d)/.exec(stamp)[1]));
        }
        if (level !== 'info') {
            record.appendChild(el('span', 'tag', level === 'onec' ? '1С' : level));
        }
        record.appendChild(el('span', null, text.replace(/^(warn|error): /, '')));
        list.appendChild(record);
        keepBottom();
    }

    // a diagnostic record: a tool call or its result, unfolded on demand
    function addNote(text) {
        const details = el('details', 'note');
        details.appendChild(el('summary', null, text.length > 120 ? text.slice(0, 120) + '…' : text));
        details.appendChild(el('pre', null, text));
        list.appendChild(details);
        keepBottom();
    }

    function showOnec(onec) {
        const names = {connected: '1С: подключено', failed: '1С: не подключено', notConfigured: '1С: не настроен'};
        onecBadge.textContent = names[onec] || '1С';
        onecBadge.title = {
            connected: 'Информационная база 1С подключена',
            failed: 'Подключиться к информационной базе 1С не удалось, причина — в записях диалога',
            notConfigured: 'В config.json нет раздела onec: информационная база 1С не подключалась'
        }[onec] || '';
        onecBadge.className = 'badge ' + onec;
        onecBadge.hidden = false;
    }

    // ------------------------------------------------------------ the events of the program

    function handle(event) {
        switch (event.event) {
            case 'connected':
                phase = 'ready';
                showOnec(event.onec);
                focusInput();
                break;
            case 'user':
                answering = true;
                addUser(event.text);
                showTyping();
                break;
            case 'token':
                if (!current) {
                    startAnswer();
                }
                current.text += event.text;
                queueRender();
                break;
            case 'answered':
                finish();
                answering = false;
                focusInput();
                break;
            case 'cleared':
                list.textContent = '';
                break;
            case 'line':
                addLine(event.stamp, event.text);
                break;
            case 'note':
                addNote(event.text);
                break;
            case 'error':
                addLine(null, 'error: ' + event.text);
                break;
            case 'dead':
                finish();
                phase = 'dead';
                addLine(null, 'error: ' + event.text);
                break;
            case 'rejected':
                // asked while the session could not: the text goes back to the input
                answering = false;
                hideTyping();
                if (event.text) {
                    question.value = event.text;
                    autosize();
                }
                break;
        }
        refresh();
    }

    function queueRender() {
        if (renderQueued) {
            return;
        }
        renderQueued = true;
        window.requestAnimationFrame(function () {
            renderQueued = false;
            render();
        });
    }

    function onMessage(e) {
        if (e.data && typeof e.data === 'object') {
            handle(e.data);
        }
    }

    function post(message) {
        if (bridge) {
            // the object itself: a string would reach the program as a JSON string literal, not as the object
            bridge.postMessage(message);
        }
    }

    // ------------------------------------------------------------ wiring

    question.addEventListener('input', function () {
        autosize();
        refresh();
    });

    question.addEventListener('keydown', function (e) {
        if (e.key === 'Enter' && !e.shiftKey && !e.isComposing) {
            e.preventDefault();
            submit();
        }
    });

    document.getElementById('composer').addEventListener('submit', function (e) {
        e.preventDefault();
        submit();
    });

    clear.addEventListener('click', function () {
        post({method: 'clear'});
    });

    feed.addEventListener('scroll', function () {
        follow = atBottom();
        jump.hidden = follow;
    });

    jump.addEventListener('click', function () {
        follow = true;
        feed.scrollTop = feed.scrollHeight;
        jump.hidden = true;
    });

    // a file or a link dropped on the window must not replace the transcript
    window.addEventListener('dragover', function (e) {
        e.preventDefault();
    });
    window.addEventListener('drop', function (e) {
        e.preventDefault();
    });

    refresh();

    if (bridge) {
        bridge.addEventListener('message', onMessage);
        post({method: 'ready'});
    } else {
        preview();
    }

    // ------------------------------------------------------------ without the agent: a sample

    function preview() {
        const answer = [
            '## Остатки по складу за декабрь\n\n',
            'По данным **регистра остатков** на 22.12.2026:\n\n',
            '| Номенклатура | Склад | Количество |\n',
            '|---|---|---:|\n',
            '| Болт М12 | Основной | 240 |\n',
            '| Гайка М12 | Основной | 118 |\n\n',
            'Запрос, который это вернул:\n\n',
            '```bsl\nВЫБРАТЬ Номенклатура.Наименование, КоличествоОстаток\n',
            'ИЗ РегистрНакопления.ТоварыНаСкладах.Остатки\nГДЕ Склад = &Склад\n```\n\n',
            'Подробности — в [справке 1С](https://its.1c.ru).\n'
        ].join('');
        const steps = [
            function () { handle({event: 'connected', onec: 'connected'}); },
            function () { handle({event: 'user', text: 'Покажи остатки по складу за декабрь'}); },
            function () { handle({event: 'note', text: 'tool call: onec_query {"query": "ВЫБРАТЬ Спр.Ссылка ИЗ Справочник.Склады КАК Спр ГДЕ Спр.Наименование = \"Основной\""}'}); },
            function () { handle({event: 'note', text: 'tool result: {"columns":["Ссылка"],"rows":[["Основной"]],"rowCount":1,"totalRows":1,"truncated":false}'}); },
            function () { handle({event: 'line', stamp: '2026/12/22 16:42:53.714', text: 'warn: onec_query: запрос неудачен, попробую по-другому'}); },
            function () { handle({event: 'line', stamp: '2026/12/22 16:42:54.002', text: 'warn: onec_query: запрос неудачен, попробую по-другому'}); }
        ];
        steps.forEach(function (step, i) {
            setTimeout(step, 150 + i * 150);
        });
        let at = 0;
        (function stream() {
            if (at < answer.length) {
                handle({event: 'token', text: answer.slice(at, at + 10)});
                at += 10;
                setTimeout(stream, 25);
            } else {
                handle({event: 'answered'});
            }
        })();
    }
}());
