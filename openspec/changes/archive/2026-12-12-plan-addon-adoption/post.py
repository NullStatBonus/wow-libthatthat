"""Post the reviewed adoption issues using the signed-in GitHub CLI."""
import json
from pathlib import Path
import subprocess

owner = "NullStatBonus"
names = ["wow-libthatthat", "wow-keepthat", "wow-closestvendor", "wow-dontdothat", "wow-sellthat"]


def gh(*args):
    return subprocess.check_output(["gh", *args], text=True).strip()


def comment_once(url, text):
    comments = json.loads(gh("issue", "view", url, "--json", "comments"))
    if not any(c["body"].splitlines() == text.splitlines() for c in comments["comments"]):
        print(gh("issue", "comment", url, "--body", text))


def main():
    drafts = {}
    for name in names:
        repo = owner + "/" + name
        title, body = (Path(__file__).parent / "issues" / (name + ".md")).read_text().split("\n", 1)
        title = title.removeprefix("# ")
        if gh("repo", "view", repo, "--json", "hasIssuesEnabled", "--jq", ".hasIssuesEnabled") != "true":
            raise SystemExit("Issues disabled for " + repo)
        issues = json.loads(gh("issue", "list", "-R", repo, "--state", "all", "--limit", "1000",
                               "--json", "title,url,state"))
        matches = [issue for issue in issues if issue["title"] == title]
        if len(matches) > 1 or (matches and matches[0]["state"] != "OPEN") or len(issues) == 1000:
            raise SystemExit("Review issue history for " + repo)
        drafts[repo] = (title, body.strip(), matches[0]["url"] if matches else None)

    tracker = None
    links = []
    for repo, (title, body, url) in drafts.items():
        if tracker:
            body += "\n\nRelease tracker " + tracker
        if not url:
            url = gh("issue", "create", "-R", repo, "--title", title, "--body", body)
        print(url, flush=True)
        if not tracker:
            tracker = url
        else:
            if tracker not in gh("issue", "view", url, "--json", "body", "--jq", ".body"):
                comment_once(url, "Release tracker " + tracker)
            links.append("- [ ] " + url)
    comment = "## Consumer issues\n" + "\n".join(links)
    comment_once(tracker, comment)


if __name__ == "__main__":
    main()
