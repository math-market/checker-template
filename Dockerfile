# Sandbox image for this problem's checker.
#
# Deliberately minimal: readable in ten seconds, so you know exactly what runs.
# You build it from the repository you just cloned, so the checker inside the
# image is the checker you read — nothing is downloaded from us. To confirm:
#
#   docker run --rm --entrypoint cat checker /task/check.py | diff - check.py
#
# The base is pinned BY DIGEST, not by tag: a tag such as python:3.12-slim moves,
# so without the digest two people building the same commit months apart could
# get different environments and a settled result might not reproduce.
FROM python:3.12-slim@sha256:57cd7c3a7a273101a6485ba99423ee568157882804b1124b4dd04266317710de
WORKDIR /task
COPY check.py /task/check.py
USER 65534:65534
ENTRYPOINT ["python3", "/task/check.py"]
