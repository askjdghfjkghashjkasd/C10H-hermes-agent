const fs = require("fs");
const path = "C:\\Users\\Lenovo\\AppData\\Local\\hermes\\.env";
const txt = fs.readFileSync(path, "utf8");
const get = (k) => { const m = txt.match(new RegExp("^" + k + "=(.*)$", "m")); return m ? m[1].trim() : ""; };
const dk = get("DEEPSEEK_API_KEY");
const fk = get("FIREWORKS_API_KEY");
console.log("DEEPSEEK_API_KEY 前缀:", dk.slice(0,5) + "..." + dk.slice(-4), "长度", dk.length);
console.log("FIREWORKS_API_KEY 前缀:", fk.slice(0,5) + "..." + fk.slice(-4), "长度", fk.length);

async function probe(name, url, key) {
  try {
    const r = await fetch(url, { headers: { Authorization: "Bearer " + key } });
    const body = await r.text();
    console.log(`[${name}] HTTP ${r.status} :: ${body.slice(0, 400)}`);
  } catch (e) {
    console.log(`[${name}] 网络错误: ${e.message}`);
  }
}
(async () => {
  await probe("deepseek /models", "https://api.deepseek.com/models", dk);
  await probe("fireworks /models", "https://api.fireworks.ai/inference/v1/models", fk);
})();
