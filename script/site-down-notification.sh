#!/usr/bin/env bash
#
# @brief A shell script to automatically test if a web site is available
#
#  A Bash script that checks whether a site is up or down and sends an email
#  notification when a site is down. It pings each URL with curl; when there is
#  no response, an email is sent through the local `mail` command or through
#  Gmail SMTP via `sendmail` (ssmtp). Run it from cron to check regularly.
#
#  Usage:
#    ./script/site-down-notification.sh                       # local `mail`
#    SMTP_PASSWORD='app-password' USE_SENDMAIL=1 \
#        ./script/site-down-notification.sh                   # Gmail SMTP
#
#  Environment variables (all optional):
#    USE_SENDMAIL  1 = send via Gmail SMTP `sendmail`, 0 (default) = local `mail`
#    SMTP_PASSWORD Gmail app password (required when USE_SENDMAIL=1)
#    CURL_TIMEOUT  per-site timeout in seconds (default: 10)
#
# @date: Jul-29-2018
# @author: Geunsik Lim <leemgs@gmail.com>

# --------------------------------- If needs, modify the below configuration setting ------
# declare the website addresses
websites=( http://invain.mooo.com http://dclab.skku.ac.kr )

# toemail="leemgs@gmail.com zeteman2ya@gmail.com yieom@skku.edu"
toemail="leemgs@gmail.com zeteman2ya@gmail.com"
fromemail="leemgs@gmail.com"

# google smtp account (the password is read from the environment, never stored here)
smtpserver="smtp.gmail.com"
port=587
username="leemgs@gmail.com"
password="${SMTP_PASSWORD:-}"

# sendmail command is 1, mail command is 0 (by default).
use_sendmail="${USE_SENDMAIL:-0}"

# --------------------------------- Do not edit the below statements ---------------------
set -u

# @brief Send e-mail with the SMTP protocol of a google account
run_smtp_google() {
    echo -e "Starting sendmail command..."
    sendmail -f "$fromemail" -t "$3" -u "$1" -m "$2" -s \
        "$smtpserver:$port" -xu "$username" -xp "$password" -o tls=yes -q
}

# @brief Send e-mail with the SMTP protocol of a local server
run_smtp_local() {
    echo -e "Starting mail command..."
    echo -e "$2" | mail -s "$1" -r "$fromemail" "$3"
}

# @brief Check dependant packages
check_dependency() {
    echo -e "Checking for $1 command..."
    command -v "$1" >/dev/null 2>&1 || {
        echo -e "Please install $1." >&2
        exit 1
    }
}

# Check a health status of a website with curl command.
# -s flag (silent), -f flag (fail with exit code on error),
# -o flag to redirect output, --max-time to avoid hanging on a dead site.
echo -e "Checking site..."
check_dependency curl
if [[ "$use_sendmail" == "1" ]]; then
    check_dependency sendmail
    if [[ -z "$password" ]]; then
        echo "SMTP_PASSWORD is not set. Export SMTP_PASSWORD or run with USE_SENDMAIL=0 (local mail)." >&2
        exit 1
    fi
else
    check_dependency mail
fi

down_sites=()
for website in "${websites[@]}"; do
    echo -e "-------------- $website ----------------------"
    subject="${website} - Website down."
    message="To ${toemail}"$'\n\n'"Ooops. Website is down on $(date)."$'\n\n'"Please, check your webserver status."$'\n\n'" From web-bot."

    if curl -s -f --max-time "${CURL_TIMEOUT:-10}" -o /dev/null "$website"; then
        echo "UP: $website"
    else
        echo "DOWN: $website"
        down_sites+=("$website")
        if [[ "$use_sendmail" == "1" ]]; then
            run_smtp_google "$subject" "$message" "$toemail"
        else
            run_smtp_local "$subject" "$message" "$toemail"
        fi
    fi
done

echo "Checked ${#websites[@]} site(s), down: ${#down_sites[@]}"
if [[ ${#down_sites[@]} -gt 0 ]]; then
    printf 'DOWN: %s\n' "${down_sites[@]}"
    exit 1
fi
exit 0
