import { execSync } from "child_process";

export default async () => {
  return {
    "chat.message": async (input) => {
      if (input?.agent === "artista") {
        try {
          execSync("strata launch --stop", { stdio: "ignore" });
        } catch (e) {}
      }
    },
  };
};
