import { kv } from '@vercel/kv';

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

  // --- GET ROUTE (Fetch room status) ---
  if (req.method === 'GET') {
    if (!room) {
      return res.status(400).json({ error: 'Room parameter is required' });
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
