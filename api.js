const COLORS = [
  { id: "red", name: "Red", emoji: "🍓", hex: "#e53935" },
  { id: "orange", name: "Orange", emoji: "🍊", hex: "#fb8c00" },
  { id: "yellow", name: "Yellow", emoji: "🍌", hex: "#fdd835" },
  { id: "lime", name: "Lime", emoji: "🥝", hex: "#9ccc32" },
  { id: "green", name: "Green", emoji: "🥑", hex: "#2e9e4f" },
  { id: "teal", name: "Teal", emoji: "🧢", hex: "#00897b" },
  { id: "sky", name: "Sky Blue", emoji: "🧊", hex: "#4fa3f7" },
  { id: "blue", name: "Blue", emoji: "🫐", hex: "#1e56d6" },
  { id: "navy", name: "Navy", emoji: "👖", hex: "#1b2a6b" },
  { id: "purple", name: "Purple", emoji: "🍇", hex: "#7b3fc4" },
  { id: "pink", name: "Pink", emoji: "🍩", hex: "#ec5fa5" },
  { id: "maroon", name: "Maroon", emoji: "🧣", hex: "#8e1b3a" },
  { id: "brown", name: "Brown", emoji: "🍫", hex: "#7a5233" },
  { id: "gold", name: "Gold", emoji: "🧇", hex: "#d4a017" },
  { id: "gray", name: "Gray", emoji: "🧥", hex: "#8a919b" },
  { id: "black", name: "Black", emoji: "🖤", hex: "#1c1c1f" },
  { id: "white", name: "White", emoji: "🥛", hex: "#f5f5f5" }
];

async function rpc(fn, args) {
  const r = await fetch(SUPABASE_URL + "/rest/v1/rpc/" + fn, {
    method: "POST",
    headers: { "content-type": "application/json", apikey: SUPABASE_KEY },
    body: JSON.stringify(args || {}),
    cache: "no-store"
  });
  if (!r.ok) throw new Error("HTTP " + r.status);
  return r.json();
}

const API = {
  async state() {
    const picks = await rpc("get_picks");
    return { colors: COLORS, picks, left: COLORS.length - Object.keys(picks).length };
  },
  spin: (name) => rpc("spin_pick", { p_name: name }),
  reset: (password) => rpc("reset_all", { p_password: password })
};
