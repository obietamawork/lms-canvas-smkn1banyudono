// k6 load test: 40 students log in once, then browse like a normal lesson.
// Run it with deploy/loadtest/run.sh.
import http from "k6/http";
import { check, sleep, group } from "k6";
import { Rate, Trend } from "k6/metrics";

const BASE = __ENV.BASE_URL || "http://web:80";
const HOST = __ENV.CANVAS_DOMAIN || "canvas.localhost:3000";
const COURSE = __ENV.COURSE_ID;
const PASSWORD = "BebanUji-2026";
const USERS = Number(__ENV.USERS || 40);

const failed = new Rate("page_failed");
const page = new Trend("page_ms", true);

export const options = {
  // k6 clears cookies between iterations by default, which would log every
  // student out after the first pass.
  noCookiesReset: true,
  scenarios: {
    students: {
      executor: "ramping-vus",
      startVUs: 0,
      stages: [
        { duration: "30s", target: USERS },
        { duration: __ENV.HOLD || "2m", target: USERS },
        { duration: "15s", target: 0 },
      ],
    },
  },
  thresholds: {
    page_failed: ["rate<0.01"],
    page_ms: ["p(95)<2000"],
  },
};

const params = { headers: { Host: HOST }, redirects: 5 };

function get(path, name) {
  const res = http.get(`${BASE}${path}`, { ...params, tags: { name } });
  page.add(res.timings.duration);
  failed.add(res.status !== 200);
  check(res, { [`${name} 200`]: (r) => r.status === 200 });
  return res;
}

export function setup() {
  if (!COURSE) throw new Error("set COURSE_ID (printed by seed.sh loadtest apply)");
}

export default function () {
  const login = `uji${String(((__VU - 1) % USERS) + 1).padStart(2, "0")}`;

  // Log in once per virtual user; k6 keeps cookies for the whole run.
  if (__ITER === 0) {
    const form = http.get(`${BASE}/login/canvas`, params);
    const token = form.html().find("input[name=authenticity_token]").first().attr("value");
    const res = http.post(
      `${BASE}/login/canvas`,
      {
        authenticity_token: token,
        "pseudonym_session[unique_id]": login,
        "pseudonym_session[password]": PASSWORD,
      },
      { ...params, redirects: 0, tags: { name: "login" } }
    );
    page.add(res.timings.duration);
    failed.add(res.status !== 302);
    check(res, { "login 302": (r) => r.status === 302 });
  }

  group("lesson", () => {
    get("/", "dashboard");
    sleep(1 + Math.random() * 2);
    get(`/courses/${COURSE}`, "course home");
    sleep(1 + Math.random() * 2);
    get(`/courses/${COURSE}/modules`, "modules");
    sleep(1 + Math.random() * 2);
    get(`/courses/${COURSE}/grades`, "grades");
    sleep(1 + Math.random() * 2);
    get("/api/v1/courses?include[]=term", "api courses");
    sleep(2 + Math.random() * 3);
  });
}
