# Service Installation

Follow these instructions to add a system service to your target so you can 
automatically start / stop the chip-evse-app on your platform.


1. scp the chip-evse-app into /home/root

    ```bash
    scp out/linux-arm64-evse-clang/chip-evse-app  root@targetip:/home/root/
    ```

2. scp the chip-evse-app.service into /etc/systemd/system/

    ```bash
    scp examples/evse-app/service/chip-evse-app.service  root@targetip:/etc/systemd/system/
    ```

3. Enable the service:

    ```bash
    systemctl daemon-reload 
    systemctl enable chip-evse-app
    ```

4. Start the service:

    ```bash
    systemctl start chip-evse-app
    ```

5. Check the status:

    ```bash
    systemctl status chip-evse-app
    ```

## Viewing  logs

View recent logs (last 50 lines)

```bash
journalctl -u chip-evse-app -n 50
```

Follow logs in real-time (like tail -f)


```bash
journalctl -u chip-evse-app -f
```

View logs from the last hour with timestamps

```bash
journalctl -u chip-evse-app --since '1 hour ago' -o short-full
```

View all logs including errors

```bash
journalctl -u chip-evse-app --no-pager
```