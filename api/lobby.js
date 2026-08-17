import { Redis } from '@upstash/redis';

const kv = new Redis({
  url: process.env.UPSTASH_REDIS_REST_URL || process.env.KV_REST_API_URL || '',
  token: process.env.UPSTASH_REDIS_REST_TOKEN || process.env.KV_REST_API_TOKEN || '',
});

export default async function handler(req, res) {
  // Enable CORS
  res.setHeader('Access-Control-Allow-Credentials', true);
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET,OPTIONS,PATCH,DELETE,POST,PUT');
  res.setHeader(
    'Access-Control-Allow-Headers',
    'X-CSRF-Token, X-Requested-With, Accept, Accept-Version, Content-Length, Content-MD5, Content-Type, Date, X-Api-Version'
  );

  if (req.method === 'OPTIONS') {
    res.status(200).end();
    return;
  }

  const { room } = req.query;

  // --- GET ROUTE (Fetch room status or diagnostics page) ---
  if (req.method === 'GET') {
    if (!room) {
      res.setHeader('Content-Type', 'text/html');
      return res.status(200).send(DIAGNOSTIC_HTML);
    }

    const roomId = room.toUpperCase();
    try {
      const state = await kv.get(`room:${roomId}`);
      if (!state) {
        return res.status(404).json({ error: 'Room not found' });
      }
      return res.status(200).json(state);
    } catch (e) {
      return res.status(500).json({ error: `Internal error: ${e.message}` });
    }
  }

  // --- POST ROUTE (State modifications) ---
  if (req.method === 'POST') {
    const { action, senderId, data } = req.body;

    if (!action) {
      return res.status(400).json({ error: 'Action parameter is required' });
    }

    try {
      // 1. Create Room (Does not require a pre-existing room key)
      if (action === 'create') {
        const roomId = _generateRoomCode();
        const myId = _generateId();
        const host = { id: myId, name: data.playerName, isHost: true };

        const initialState = {
          roomId,
          gameType: data.gameType || 'truth_dare',
          status: 'lobby',
          players: [host],
          chats: [],
          actions: [], // Queue of guest actions
          gameState: {},
          lastUpdated: Date.now(),
        };

        // Cache room for 2 hours (7200 seconds)
        await kv.set(`room:${roomId}`, initialState, { ex: 7200 });
        return res.status(200).json({ state: initialState, myId });
      }

      // All other actions require a room ID parameter
      if (!room) {
        return res.status(400).json({ error: 'Room parameter is required for this action' });
      }

      const roomId = room.toUpperCase();
      const roomKey = `room:${roomId}`;
      const state = await kv.get(roomKey);

      if (!state) {
        return res.status(404).json({ error: 'Room not found' });
      }

      // 2. Join Room
      if (action === 'join') {
        const myId = _generateId();
        const newPlayer = { id: myId, name: data.playerName, isHost: false };

        // Prevent duplicate players
        if (!state.players.some((p) => p.name === newPlayer.name)) {
          state.players.push(newPlayer);
        } else {
          // If name collision, assign new unique nickname
          newPlayer.name = `${newPlayer.name}_${Math.floor(Math.random() * 100)}`;
          state.players.push(newPlayer);
        }

        state.lastUpdated = Date.now();
        await kv.set(roomKey, state, { ex: 7200 });
        return res.status(200).json({ state, myId });
      }

      // 3. Leave Room
      if (action === 'leave') {
        state.players = state.players.filter((p) => p.id !== senderId);

        // If lobby is empty, clean it up from cache
        if (state.players.length === 0) {
          await kv.del(roomKey);
          return res.status(200).json({ message: 'Room closed' });
        }

        // If host left, reassign host role to another player
        const hasHost = state.players.some((p) => p.isHost);
        if (!hasHost && state.players.length > 0) {
          state.players[0].isHost = true;
        }

        state.lastUpdated = Date.now();
        await kv.set(roomKey, state, { ex: 7200 });
        return res.status(200).json({ state });
      }

      // 4. Change Game Type (Host only)
      if (action === 'change_game') {
        state.gameType = data.gameType;
        state.gameState = {};
        state.actions = [];
        state.lastUpdated = Date.now();
        await kv.set(roomKey, state, { ex: 7200 });
        return res.status(200).json({ state });
      }

      // 5. Start Game (Host only)
      if (action === 'start_game') {
        state.status = 'playing';
        state.gameState = data.gameState || {};
        state.actions = [];
        state.lastUpdated = Date.now();
        await kv.set(roomKey, state, { ex: 7200 });
        return res.status(200).json({ state });
      }

      // 6. Game Actions (Host calls this to sync updates and clear actions queue)
      if (action === 'game_action') {
        state.gameState = { ...state.gameState, ...data };
        state.actions = []; // Clear pending action queue since Host just resolved them
        state.lastUpdated = Date.now();
        await kv.set(roomKey, state, { ex: 7200 });
        return res.status(200).json({ state });
      }

      // 7. Guest Actions (Guests push actions to the queue)
      if (action === 'guest_action') {
        state.actions = state.actions || [];
        state.actions.push({ senderId, ...data });
        state.lastUpdated = Date.now();
        await kv.set(roomKey, state, { ex: 7200 });
        return res.status(200).json({ state });
      }

      // 8. Chat Message (Send chat)
      if (action === 'chat') {
        const chatMsg = {
          senderName: data.senderName,
          message: data.message,
          timestamp: Date.now(),
        };
        state.chats = state.chats || [];
        state.chats.push(chatMsg);

        // Keep last 50 chat messages only to optimize cache memory payload
        if (state.chats.length > 50) {
          state.chats.shift();
        }

        state.lastUpdated = Date.now();
        await kv.set(roomKey, state, { ex: 7200 });
        return res.status(200).json({ state });
      }

      return res.status(400).json({ error: 'Unknown action' });
    } catch (e) {
      return res.status(500).json({ error: `Action failed: ${e.message}` });
    }
  }

  res.status(405).json({ error: 'Method not allowed' });
}

// Helpers
function _generateRoomCode() {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
  let code = '';
  for (let i = 0; i < 4; i++) {
    code += chars.charAt(Math.floor(Math.random() * chars.length));
  }
  return code;
}

function _generateId() {
  return Date.now().toString() + Math.floor(Math.random() * 1000).toString();
}

const DIAGNOSTIC_HTML = `<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Lobby Diagnostics</title>
  <style>
    body {
      background-color: #0e0b1e;
      margin: 0;
      padding: 40px 20px;
      display: flex;
      justify-content: center;
      align-items: center;
      min-height: 100vh;
      box-sizing: border-box;
    }
    .spin {
      animation: spin 0.8s linear infinite;
    }
    @keyframes spin {
      to { transform: rotate(360deg); }
    }
  </style>
</head>
<body>
  <div id="root"></div>

  <script src="https://unpkg.com/react@18/umd/react.production.min.js" crossorigin></script>
  <script src="https://unpkg.com/react-dom@18/umd/react-dom.production.min.js" crossorigin></script>
  <script src="https://unpkg.com/@babel/standalone/babel.min.js"></script>

  <script type="text/babel">
    const { useState, useCallback, useRef } = React;

    const STEPS = [
      { key: "create", label: "Create room" },
      { key: "read", label: "Read room state" },
      { key: "join", label: "Guest joins" },
      { key: "chat", label: "Send chat message" },
      { key: "guest_action", label: "Queue guest action" },
      { key: "start_game", label: "Host starts game" },
      { key: "cleanup", label: "Both players leave" },
      { key: "gone", label: "Confirm room cleared" },
    ];

    const CheckIcon = () => (
      <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="var(--teal)" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" style={{marginRight: 4}}>
        <path d="M20 6 9 17l-5-5"/>
      </svg>
    );

    const XIcon = () => (
      <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="var(--magenta)" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" style={{marginRight: 4}}>
        <path d="M18 6 6 18M6 6l12 12"/>
      </svg>
    );

    const LoaderIcon = () => (
      <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" className="spin" style={{marginRight: 4}}>
        <path d="M21 12a9 9 0 1 1-6.219-8.56"/>
      </svg>
    );

    const ZapIcon = () => (
      <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="var(--amber)" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
        <path d="m13 2-2 10h9L11 22l2-10H5L13 2z"/>
      </svg>
    );

    const RefreshIcon = () => (
      <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
        <path d="M3 12a9 9 0 0 1 9-9 9.75 9.75 0 0 1 6.74 2.74L21 8M21 3v5h-5M21 12a9 9 0 0 1-9 9 9.75 9.75 0 0 1-6.74-2.74L3 16M3 21v-5h5"/>
      </svg>
    );

    const ChevronIcon = ({ className }) => (
      <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="var(--muted)" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className} style={{marginLeft: 'auto', transition: 'transform 0.15s ease'}}>
        <path d="m6 9 6 6 6-6"/>
      </svg>
    );

    function StatusPill({ status }) {
      const map = {
        idle: { text: "waiting", cls: "pill-idle" },
        running: { text: "running", cls: "pill-running" },
        pass: { text: "pass", cls: "pill-pass" },
        fail: { text: "fail", cls: "pill-fail" },
      };
      const s = map[status] || map.idle;
      return <span className={\`pill \${s.cls}\`}>{s.text}</span>;
    }

    function RoomStatusPanel({ apiBase }) {
      const [results, setResults] = useState(
        Object.fromEntries(STEPS.map((s) => [s.key, { status: "idle", ms: null, detail: null, error: null }]))
      );
      const [running, setRunning] = useState(false);
      const [openKey, setOpenKey] = useState(null);
      const [roomId, setRoomId] = useState(null);
      const ctx = useRef({});

      const setStep = (key, patch) =>
        setResults((r) => ({ ...r, [key]: { ...r[key], ...patch } }));

      const timed = async (fn) => {
        const t0 = performance.now();
        try {
          const res = await fn();
          const ms = Math.round(performance.now() - t0);
          return { ok: true, ms, data: res };
        } catch (e) {
          const ms = Math.round(performance.now() - t0);
          return { ok: false, ms, error: e.message || String(e) };
        }
      };

      const call = async (method, params, body) => {
        const qs = params ? \`?\${new URLSearchParams(params)}\` : "";
        const res = await fetch(\`\${apiBase}\${qs}\`, {
          method,
          headers: body ? { "Content-Type": "application/json" } : undefined,
          body: body ? JSON.stringify(body) : undefined,
        });
        const json = await res.json().catch(() => ({}));
        if (!res.ok) throw new Error(json.error || \`HTTP \${res.status}\`);
        return json;
      };

      const runAll = useCallback(async () => {
        setRunning(true);
        setRoomId(null);
        setResults(Object.fromEntries(STEPS.map((s) => [s.key, { status: "idle", ms: null, detail: null, error: null }])));
        ctx.current = {};

        const run = async (key, fn, note) => {
          setStep(key, { status: "running" });
          const r = await timed(fn);
          if (r.ok) {
            setStep(key, { status: "pass", ms: r.ms, detail: note ? note(r.data) : r.data, error: null });
          } else {
            setStep(key, { status: "fail", ms: r.ms, error: r.error });
          }
          return r;
        };

        const create = await run(
          "create",
          () => call("POST", null, { action: "create", data: { playerName: "Health Check Host", gameType: "diagnostic" } }),
          (d) => ({ roomId: d.state.roomId, myId: d.myId })
        );
        if (!create.ok) return setRunning(false);
        ctx.current.roomId = create.data.state.roomId;
        ctx.current.hostId = create.data.myId;
        setRoomId(ctx.current.roomId);

        const read = await run(
          "read",
          () => call("GET", { room: ctx.current.roomId }),
          (d) => ({ status: d.status, players: d.players.length })
        );
        if (!read.ok) return setRunning(false);

        const join = await run(
          "join",
          () => call("POST", { room: ctx.current.roomId }, { action: "join", data: { playerName: "Guest Bot" } }),
          (d) => ({ myId: d.myId, players: d.state.players.map((p) => p.name) })
        );
        if (!join.ok) return setRunning(false);
        ctx.current.guestId = join.data.myId;

        await run(
          "chat",
          () =>
            call("POST", { room: ctx.current.roomId }, {
              action: "chat",
              data: { senderName: "Guest Bot", message: "ping" },
            }),
          (d) => ({ chats: d.state.chats.length })
        );

        await run(
          "guest_action",
          () =>
            call("POST", { room: ctx.current.roomId }, {
              action: "guest_action",
              senderId: ctx.current.guestId,
              data: { type: "vote", value: "truth" },
            }),
          (d) => ({ queued: d.state.actions.length })
        );

        await run(
          "start_game",
          () =>
            call("POST", { room: ctx.current.roomId }, {
              action: "start_game",
              data: { gameState: { round: 1, prompt: "diagnostic prompt" } },
            }),
          (d) => ({ status: d.state.status })
        );

        await run(
          "cleanup",
          async () => {
            await call("POST", { room: ctx.current.roomId }, { action: "leave", senderId: ctx.current.guestId });
            return call("POST", { room: ctx.current.roomId }, { action: "leave", senderId: ctx.current.hostId });
          },
          () => ({ note: "room emptied" })
        );

        await run(
          "gone",
          async () => {
            try {
              await call("GET", { room: ctx.current.roomId });
              throw new Error("room still exists after cleanup");
            } catch (e) {
              if (e.message.toLowerCase().includes("not found")) return { note: "confirmed deleted" };
              throw e;
            }
          },
          (d) => d
        );

        setRunning(false);
      }, [apiBase]);

      const allDone = STEPS.every((s) => results[s.key].status === "pass" || results[s.key].status === "fail");
      const anyFail = STEPS.some((s) => results[s.key].status === "fail");
      const overall = !allDone ? "idle" : anyFail ? "fail" : "pass";

      return (
        <div className="rsp-root">
          <style>{\`
            @import url('https://fonts.googleapis.com/css2?family=Fredoka:wght@500;600;700&family=Inter:wght@400;500;600&family=JetBrains+Mono:wght@400;500&display=swap');

            .rsp-root {
              --bg: #170c22;
              --panel: #221331;
              --panel-2: #2b1840;
              --line: #3a2454;
              --magenta: #ff3d81;
              --teal: #2fe6c7;
              --amber: #ffc857;
              --text: #f5eeff;
              --muted: #9c87b5;
              font-family: 'Inter', sans-serif;
              background: var(--bg);
              color: var(--text);
              border-radius: 20px;
              padding: 28px;
              max-width: 620px;
              margin: 0 auto;
              box-shadow: 0 30px 60px -20px rgba(0,0,0,0.6);
            }
            .rsp-header { display:flex; align-items:center; justify-content:space-between; margin-bottom: 22px; }
            .rsp-title { font-family:'Fredoka', sans-serif; font-weight:600; font-size:22px; letter-spacing:-0.02em; margin:0; display:flex; align-items:center; gap:8px; }
            .rsp-sub { color: var(--muted); font-size: 13px; margin-top: 4px; }
            .rsp-banner {
              display:flex; align-items:center; gap:10px;
              padding: 12px 16px; border-radius: 14px; margin-bottom: 22px;
              font-family:'Fredoka', sans-serif; font-weight:600; font-size: 14px;
              border: 1px solid var(--line);
              background: linear-gradient(135deg, rgba(255,61,129,0.08), rgba(47,230,199,0.06));
            }
            .rsp-banner.pass { border-color: rgba(47,230,199,0.5); color: var(--teal); }
            .rsp-banner.fail { border-color: rgba(255,61,129,0.5); color: var(--magenta); }
            .rsp-banner.idle { color: var(--muted); }
            .dot { width:8px; height:8px; border-radius:50%; background: currentColor; box-shadow: 0 0 10px currentColor; }

            .ticket {
              display:flex; align-items:center; justify-content:space-between;
              background: var(--panel-2); border: 1px dashed var(--line);
              border-radius: 14px; padding: 12px 16px; margin-bottom: 22px;
            }
            .ticket-label { font-size: 11px; text-transform:uppercase; letter-spacing:0.12em; color: var(--muted); }
            .ticket-code { font-family:'JetBrains Mono', monospace; font-size: 20px; font-weight:500; color: var(--amber); letter-spacing: 0.08em; }

            .run-btn {
              font-family:'Fredoka', sans-serif; font-weight:600; font-size: 14px;
              background: var(--magenta); color: #170c22; border:none;
              padding: 10px 18px; border-radius: 999px; cursor:pointer;
              display:flex; align-items:center; gap:8px;
              transition: transform 0.15s ease, opacity 0.15s ease;
            }
            .run-btn:hover { transform: translateY(-1px); }
            .run-btn:disabled { opacity:0.6; cursor:not-allowed; transform:none; }

            .steps { position:relative; padding-left: 26px; }
            .steps::before {
              content:""; position:absolute; left: 7px; top: 6px; bottom: 6px; width: 2px;
              background: repeating-linear-gradient(180deg, var(--line) 0 6px, transparent 6px 12px);
            }
            .step { position:relative; margin-bottom: 6px; }
            .step-row {
              display:flex; align-items:center; gap:10px; padding: 10px 12px;
              border-radius: 12px; cursor: pointer; background: transparent;
              transition: background 0.15s ease;
            }
            .step-row:hover { background: var(--panel); }
            .bulb {
              position:absolute; left: -26px; top: 14px; width:12px; height:12px; border-radius:50%;
              background: var(--line); transition: all 0.2s ease;
            }
            .bulb.pass { background: var(--teal); box-shadow: 0 0 10px var(--teal); }
            .bulb.fail { background: var(--magenta); box-shadow: 0 0 10px var(--magenta); }
            .bulb.running { background: var(--amber); box-shadow: 0 0 10px var(--amber); animation: pulse 0.9s infinite; }
            @keyframes pulse { 0%,100% { opacity:1; } 50% { opacity:0.35; } }

            .step-label { flex:1; font-size: 14px; font-weight:500; }
            .step-ms { font-family:'JetBrains Mono', monospace; font-size: 12px; color: var(--muted); min-width: 52px; text-align:right; }

            .pill { font-size: 11px; font-weight:600; text-transform:uppercase; letter-spacing:0.06em; padding: 3px 9px; border-radius: 999px; }
            .pill-idle { background: rgba(156,135,181,0.15); color: var(--muted); }
            .pill-running { background: rgba(255,200,87,0.15); color: var(--amber); }
            .pill-pass { background: rgba(47,230,199,0.15); color: var(--teal); }
            .pill-fail { background: rgba(255,61,129,0.15); color: var(--magenta); }

            .detail {
              font-family:'JetBrains Mono', monospace; font-size: 12px; color: var(--muted);
              background: #120a1c; border: 1px solid var(--line); border-radius: 10px;
              padding: 10px 12px; margin: 4px 0 10px 12px; white-space: pre-wrap; word-break: break-word;
            }
            .detail.err { color: #ffb3c8; }
            .chev { color: var(--muted); }
            .chev.open { transform: rotate(180deg); }
            .hint { font-size:12px; color: var(--muted); margin-top: 18px; line-height:1.5; }
          \`}</style>

          <div className="rsp-header">
            <div>
              <p className="rsp-title"><ZapIcon />Lobby Diagnostics</p>
              <p className="rsp-sub">Live check against {apiBase}</p>
            </div>
            <button className="run-btn" onClick={runAll} disabled={running}>
              {running ? <LoaderIcon /> : <RefreshIcon />}
              {running ? "Running…" : "Run full check"}
            </button>
          </div>

          <div className={\`rsp-banner \${overall}\`}>
            <span className="dot" />
            {overall === "idle" && "Not run yet — hit Run full check to test the live endpoint."}
            {overall === "pass" && "All systems operational. Create → join → sync → cleanup all verified."}
            {overall === "fail" && "One or more steps failed — expand a row below for details."}
          </div>

          {roomId && (
            <div className="ticket">
              <div>
                <div className="ticket-label">Test room</div>
                <div className="ticket-code">{roomId}</div>
              </div>
              <div className="ticket-label">KV-backed · 2h TTL</div>
            </div>
          )}

          <div className="steps">
            {STEPS.map((s) => {
              const r = results[s.key];
              const open = openKey === s.key;
              return (
                <div className="step" key={s.key}>
                  <div className={\`bulb \${r.status}\`} />
                  <div className="step-row" onClick={() => setOpenKey(open ? null : s.key)}>
                    {r.status === "pass" && <CheckIcon />}
                    {r.status === "fail" && <XIcon />}
                    {r.status === "running" && <LoaderIcon />}
                    {r.status === "idle" && <div style={{ width: 15 }} />}
                    <span className="step-label">{s.label}</span>
                    <span className="step-ms">{r.ms != null ? \`\${r.ms}ms\` : ""}</span>
                    <StatusPill status={r.status} />
                    <ChevronIcon className={open ? "open" : ""} />
                  </div>
                  {open && (r.detail || r.error) && (
                    <div className={\`detail \${r.error ? "err" : ""}\`}>
                      {r.error ? \`Error: \${r.error}\` : JSON.stringify(r.detail, null, 2)}
                    </div>
                  )}
                </div>
              );
            })}
          </div>

          <p className="hint">
            This creates a real throwaway room, joins a simulated guest, sends a chat message,
            queues a guest action, starts the game, then has both players leave so the KV key is deleted —
            the final step confirms the 404. Safe to run repeatedly.
          </p>
        </div>
      );
    }

    const container = document.getElementById('root');
    const root = ReactDOM.createRoot(container);
    root.render(<RoomStatusPanel apiBase="/api/lobby" />);
  </script>
</body>
</html>`;
