Service Installation
====================
1. scp the chip-evse-app into /home/root
2. scp the chip-evse-app.service into /etc/systemd/system/

3. Enable the service:
systemctl daemon-reload 
systemctl enable chip-evse-app

4. Start the service:
systemctl start chip-evse-app

5. Check the status:
systemctl status chip-evse-app

6. View logs:
# View recent logs (last 50 lines)
journalctl -u chip-evse-app -n 50

# Follow logs in real-time (like tail -f)
journalctl -u chip-evse-app -f

# View logs from the last hour with timestamps
journalctl -u chip-evse-app --since '1 hour ago' -o short-full

# View all logs including errors
journalctl -u chip-evse-app --no-pager


