# Python Application Health Checker

## Project Overview

A Python-based application monitoring tool that checks whether a website or web application is available.

## Features

- Checks application availability using HTTP GET requests.
- Captures HTTP status codes.
- Measures response time.
- Detects connection errors and request timeouts.
- Identifies healthy and unhealthy applications.
- Records monitoring results in a log file.
- Accepts website URLs through command-line arguments.

## Technologies Used

- Python 3.12
- Requests
- argparse
- Linux / Ubuntu

## Setup

Clone the repository and enter the project directory.

Create and activate a virtual environment:

```bash
python3 -m venv .venv
source .venv/bin/activate
```

Install dependencies:

```bash
pip install -r requirements.txt
```

## Usage

Check a healthy website:

```bash
python app_health_checker.py https://example.com
```

Check an unavailable application:

```bash
python app_health_checker.py http://127.0.0.1:9999
```

## Logging

All health-check results are stored in:

`health_check.log`

## Learning Outcomes

- HTTP monitoring
- Python scripting
- Exception handling
- Response-time measurement
- Application availability monitoring
- Log management

## Author

Mohammad Kasim
