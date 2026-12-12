
import requests
import time
import sys
import argparse
from datetime import datetime

LOG_FILE = "health_check.log"

def check_application(url):

    timestamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    status = "UNHEALTHY"
    response_time = None
    status_code = "N/A"
    message = ""

    try:
        start_time = time.time()
        response = requests.get(url, timeout=10)
        response_time = round((time.time() - start_time) * 1000, 2)

        status_code = response.status_code

        if 200 <= status_code < 300:
            status = "HEALTHY"
            message = "Application is running."
        else:
            message = "Application returned an unsuccessful HTTP status."

    except requests.exceptions.Timeout:
        message = "Request timed out."

    except requests.exceptions.ConnectionError:
        message = "Could not connect to the application."

    except requests.exceptions.RequestException as error:
        message = str(error)

    print("=" * 50)
    print("       APPLICATION HEALTH MONITOR")
    print("=" * 50)
    print(f"Time          : {timestamp}")
    print(f"Application   : {url}")
    print(f"Status Code   : {status_code}")
    print(f"Response Time : {response_time if response_time is not None else 'N/A'} ms")
    print(f"Health Status : {status}")
    print(f"Message       : {message}")
    print("=" * 50)

    with open(LOG_FILE, "a") as log:
        log.write(
            f"{timestamp} | {url} | {status} | "
            f"{status_code} | {response_time} ms | {message}\n"
        )

    print(f"Result saved to: {LOG_FILE}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(
        description="Monitor application availability."
    )
    parser.add_argument(
        "url",
        help="Website URL to monitor"
    )

    args = parser.parse_args()
    check_application(args.url)

