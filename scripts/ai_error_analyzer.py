import sys
import os
import re
import threading
import itertools
import time
from openai import OpenAI

# ===== CONFIG =====
MODEL = "gpt-4.1-mini"  # modelo mais barato recomendado
INPUT_PRICE_PER_1K = 0.0003   # ajuste conforme modelo
OUTPUT_PRICE_PER_1K = 0.0006  # ajuste conforme modelo
# ==================

client = OpenAI(api_key=os.getenv("OPENAI_API_KEY"))

# ===== ANSI COLORS =====
GREEN = "\033[92m"
CYAN = "\033[96m"
YELLOW = "\033[93m"
RED = "\033[91m"
RESET = "\033[0m"
BOLD = "\033[1m"

def sanitize(text):
    text = re.sub(r'arn:aws:[^\s]+', '[ARN_REDACTED]', text)
    text = re.sub(r'\b\d{12}\b', '[ACCOUNT_ID]', text)
    text = re.sub(r'AKIA[0-9A-Z]{16}', '[AWS_KEY]', text)
    text = re.sub(r'(?i)secret[^=\n]*=[^\n]+', '[SECRET_REDACTED]', text)
    text = re.sub(r'https?://[^\s]+', '[URL_REDACTED]', text)
    text = re.sub(r'\b(?:\d{1,3}\.){3}\d{1,3}\b', '[IP_REDACTED]', text)
    return text

def spinner(stop_event):
    for char in itertools.cycle(['⠋','⠙','⠹','⠸','⠼','⠴','⠦','⠧','⠇','⠏']):
        if stop_event.is_set():
            break
        sys.stdout.write(f'\r{CYAN}🤖 AI ANALYSIS... {char}{RESET}')
        sys.stdout.flush()
        time.sleep(0.1)
    sys.stdout.write('\r')
    sys.stdout.flush()

# ===== READ INPUT =====
error_output = sys.stdin.read()

if not error_output.strip():
    sys.exit(0)

error_output = error_output[-3000:]
error_output = sanitize(error_output)

# ===== START TIMER =====
start_time = time.time()

stop_event = threading.Event()
t = threading.Thread(target=spinner, args=(stop_event,))
t.start()

try:
    response = client.chat.completions.create(
        model=MODEL,
        messages=[
            {
                "role": "system",
                "content": (
                    "Você é um arquiteto DevOps sênior especialista em "
                    "Terraform, AWS, Azure DevOps e debugging."
                )
            },
            {
                "role": "user",
                "content": (
                    "Analise este erro técnico. "
                    "Resuma, explique causa provável e sugira correção objetiva:\n\n"
                    f"{error_output}"
                )
            }
        ],
        temperature=0.2,
    )
finally:
    stop_event.set()
    t.join()

end_time = time.time()
elapsed = round(end_time - start_time, 2)

# ===== TOKEN USAGE =====
usage = response.usage
input_tokens = usage.prompt_tokens
output_tokens = usage.completion_tokens
total_tokens = usage.total_tokens

# ===== COST ESTIMATION =====
input_cost = (input_tokens / 1000) * INPUT_PRICE_PER_1K
output_cost = (output_tokens / 1000) * OUTPUT_PRICE_PER_1K
total_cost = input_cost + output_cost

# ===== OUTPUT =====
print(f"{GREEN}{BOLD}🤖 AI ANALYSIS:{RESET}\n")
print(response.choices[0].message.content)

print(f"\n{YELLOW}--- METRICS ---{RESET}")
print(f"{CYAN}⏱ Tempo:{RESET} {elapsed}s")
print(f"{CYAN}🔢 Tokens:{RESET} input={input_tokens} output={output_tokens} total={total_tokens}")
print(f"{CYAN}💰 Custo estimado:{RESET} ${total_cost:.6f}")