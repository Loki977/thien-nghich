import { readFileSync } from "node:fs";
import { type Hero, need, mob, gain, cost, available, award, bonus } from "./rules.ts";

// Only resolved world events can advance objectives, never journal navigation.
const steps: Record<string, string> = {
  "1.0": "root",
  "1.1": "breathe cultivate",
  "1.2": "pouch",
  "1.3": "equip dodge",
  "1.4": "sow",
  "1.5": "harvest brew",
  "1.6": "deliver",
  "1.7": "fox fox",
  "1.8": "garden",
  "1.9": "trial",
  "2.1": "exam",
  "2.2": "tablet",
  "2.3": "array",
  "2.4": "path",
  "2.5": "scroll",
  "2.6": "pet",
  "2.7": "shadow",
  "2.8": "return",
  "3.1": "echo",
  "3.2": "farm sect",
  "3.3": "fly lyra",
  "3.4": "ride wolf wolf wolf wolf",
  "3.5": "skill elder",
  "3.6": "herb herb brew2 peach",
  "3.7": "cache enemy enemy enemy enemy enemy",
  "3.8": "crew raid",
  "3.9": "boss24 elder",
};
const rows = readFileSync(new URL("../../../data/main_story.txt", import.meta.url), "utf8")
  .trim()
  .split(/\r?\n/)
  .slice(0, 27)
  .map((line) => line.split("|"));
const route = Object.keys(steps);
if (route.length !== 27 || route.some((id, i) => rows[i][0] !== id)) throw Error("STORY_VERSION");
const grants: Record<string, number[]> = {
  "1.3": [480, 60, 0],
  "1.6": [660, 90, 2],
  "1.8": [900, 150, 2],
};
const actions =
  "equip dodge sow harvest brew deliver fox garden ore foundation exam tablet array path scroll pet fly ride cache".split(
    " ",
  );
const recipe: Record<string, number> = { flowers: 3, cores: 8, ore: 2 };
const labels: Record<string, string> = { flowers: "Linh Thảo", cores: "Yêu Đan", ore: "Quặng Sao" };
const objective = (p: Hero) => steps[p.quest]?.split(" ")[p.objective];
function tutorial(p: Hero, utc: number) {
  while (p.level < 20 && p.actions.has(actions[p.level - 1])) {
    const before = p.level;
    gain(p, "lesson:" + before, BigInt(need(before)) * 400000n, utc);
    if (p.level === before) break;
  }
}
function add(p: Hero, key: string, n = 1) {
  p.stock[key] = (p.stock[key] ?? 0) + n;
}
export function story(p: Hero, id: string, action: string, utc: number) {
  const event = "story:" + id;
  if (!id || p.events.has(event)) return;
  if (action === "gather") {
    if (!available(p, "gather")) throw Error("MISSING_PILL");
    p.stock.gather--;
    p.energy += 120;
  }
  if (action === "herb") add(p, "flowers");
  if (action === "ore") add(p, "ore");
  const path = ["immortal", "divine"].includes(action);
  const current = objective(p);
  if (
    action === "path" ||
    action === "trial" ||
    action === "cultivate" ||
    (!path && !Object.hasOwn(hints, action) && !["ore", "gather"].includes(action))
  )
    throw Error("INVALID_EVENT");
  if (path && current === "path") {
    p.path = action;
    action = "path";
  }
  p.events.add(event);
  if (actions.includes(action)) p.actions.add(action);
  tutorial(p, utc);
  if (current !== action) return;
  switch (action) {
    case "breathe":
      p.energy += 30;
      break;
    case "pouch":
      p.stage = 1;
      break;
    case "equip":
      p.stage = 2;
      break;
    case "sow":
      p.stage = 4;
      break;
    case "harvest":
      p.stage = 5;
      add(p, "flowers");
      break;
    case "brew":
      p.stock.flowers--;
      add(p, "pills", 2);
      break;
    case "deliver":
      p.stock.pills--;
      p.stage = 6;
      break;
    case "fox":
      p.fox++;
      break;
    case "garden":
      p.stage = 8;
      break;
    case "exam":
      p.stage = 9;
      break;
    case "shadow":
      p.stage = 10;
      break;
    case "return":
      p.stage = 11;
      break;
  }
  if (++p.objective < steps[p.quest].split(" ").length) return;
  const grant = grants[p.quest];
  if (grant) {
    p.energy += grant[0];
    p.locked += grant[1];
    if (grant[2]) add(p, "gather", grant[2]);
  }
  if (p.quest === "1.3") add(p, "seeds");
  if (p.quest === "1.4") p.stock.seeds--;
  p.quest = route[route.indexOf(p.quest) + 1] ?? "done";
  p.objective = 0;
}
export function changePath(p: Hero, path: string) {
  if (
    !p.path ||
    p.changed ||
    p.path === path ||
    !["immortal", "divine"].includes(path) ||
    p.quest > "3.5"
  )
    throw Error("PATH_LOCKED");
  p.path = path;
  p.changed = true;
}
export function meditate(p: Hero, seconds: number) {
  if (!Number.isSafeInteger(seconds) || seconds < 0 || p.realm === 1) throw Error("INVALID_STATE");
  p.energy += seconds;
}
export function hunt(p: Hero, id: string, mobLevel: number, marked: boolean, utc: number, hunted = 0) {
  const event = "kill:" + id;
  if (!id || p.events.has(event)) return;
  const boost = marked && p.guided < 30;
  const base = mob(p.level) * (boost ? 5n : 1n);
  const d = mobLevel - p.level,
    level = p.level;
  gain(p, event, award(base, d, 1, 0, bonus(p, 0), hunted), utc);
  if (boost) p.guided++;
  if (d > -15) {
    p.energy += 10;
    add(p, "cores");
    if (level < 20) p.locked++;
  }
  tutorial(p, utc);
}
export function craft(p: Hero, utc: number) {
  if (
    p.quest !== "1.9" ||
    p.stock.foundation ||
    Object.entries(recipe).some(([k, n]) => available(p, k) < n)
  )
    throw Error("MISSING");
  for (const [k, n] of Object.entries(recipe)) p.stock[k] -= n;
  add(p, "foundation");
  p.actions.add("foundation");
  tutorial(p, utc);
}
const hints: Record<string, string> = {
  root: "Tìm Tạ Vân để trắc linh căn",
  breathe: "N · Dẫn khí bên suối",
  cultivate: "U · Vào Luyện Khí",
  pouch: "Nhận túi từ Tạ Vân",
  equip: "Mặc kiếm Mặc Lão tặng",
  dodge: "Né ngang ở cọc tập",
  sow: "Gieo hạt ở vườn A Đào",
  harvest: "Hái Linh Thảo",
  brew: "Luyện Hồi Xuân Đan",
  deliver: "Giao 1 Hồi Xuân Đan cho A Đào",
  fox: "Hạ Hỏa hồ ở Đồng Kim Diệp",
  garden: "Cứu vườn rồi theo Bạch Lộc",
  exam: "Dự khảo hạch nhập tông",
  tablet: "Đọc bia ngoại môn",
  array: "Khảo sát tàn trận",
  path: "Thử Tu Tiên và Tu Thần · được đổi một lần đến hết 3.5",
  scroll: "Tìm tàn quyển",
  pet: "Ra lệnh cho linh thú",
  shadow: "Đánh lui Huyết ảnh",
  return: "Trở về thôn",
  echo: "Gặp Tạ Vân nhận Đạo Ấn",
  farm: "Thu hoạch một vụ",
  sect: "I · Lập sơn môn",
  fly: "Ngự kiếm đến Trúc Lâm",
  lyra: "Gặp Lyra",
  ride: "Cưỡi Bạch Lộc",
  wolf: "Dọn đường qua đàn sói",
  skill: "Thi triển kỹ năng",
  elder: "Gặp Mặc Lão",
  herb: "Hái Linh Thảo",
  brew2: "Luyện Tụ Khí Đan",
  peach: "Gặp A Đào",
  cache: "Mở rương Trúc Lâm",
  enemy: "Dẹp địch trong bí cảnh",
  crew: "Mời hai đồng môn hoặc ghép đội",
  raid: "Giữ ấn và hạ Huyết Ma sứ giả",
  boss24: "Hạ Huyền Quy Hai Đầu",
};
export function guide(p: Hero) {
  const q = p.quest,
    i = route.indexOf(q),
    grant = grants[q];
  const hint = (action: string, text: string) => ({
    quest: q,
    action,
    text,
    level: p.level,
    xp: p.xp,
    need: need(p.level),
    title: q === "3.1" ? "Đạo cơ hồi hưởng" : (rows[i]?.[1] ?? "Hoàn tất chương 3"),
    reward: grant
      ? grant[0] + " linh khí · " + grant[1] + " Xu khóa" + (grant[2] ? " · 2 Tụ Khí Đan" : "")
      : "Tiến độ chính tuyến",
  });
  if (q === "done") return hint("done", "Đã hoàn thành 3.9 · Trần thử nghiệm cấp 20");
  if (q !== "1.9") return hint(objective(p), hints[objective(p)]);
  if (p.trial) return hint("resume", "Tiếp tục lôi kiếp đang diễn ra");
  if (!p.stock.foundation) {
    for (const [k, n] of Object.entries(recipe)) {
      const missing = n - available(p, k);
      if (missing > 0)
        return hint(
          k,
          "Còn thiếu " +
            missing +
            " " +
            labels[k] +
            " · " +
            (
              { flowers: "Hái ở vườn", cores: "Săn yêu thú", ore: "Phá mạch quặng" } as Record<
                string,
                string
              >
            )[k],
        );
    }
  }
  if (p.energy < cost(p))
    return hint("meditate", "N · Thiền thêm " + (cost(p) - p.energy) + " giây ở tốc độ gốc");
  if (p.step < 13) return hint("cultivate", "U · Tăng tầng Luyện Khí");
  if (!p.stock.foundation) return hint("craft", "U · Luyện Trúc Cơ Đan");
  if (p.level < 10 || p.xp < need(10)) return hint("hunt", "Săn yêu thú đến khi đầy EXP cấp 10");
  if (p.mp < p.maxMp) return hint("recover", "Hồi đầy MP trước khi dẫn lôi");
  return hint("trial", "U · Dẫn lôi đột phá Trúc Cơ");
}
