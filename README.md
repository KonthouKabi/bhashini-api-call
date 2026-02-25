# bhashini-api-call

Shell script utilities for calling the Bhashini language AI APIs. Supports Automatic Speech Recognition (ASR), Text-to-Speech (TTS), and Neural Machine Translation (NMT) tasks via curl with centralized token-based authentication.

## Overview

This repository provides bash/sh scripts that interface with the [Bhashini Dhruva API](https://dhruva-api.bhashini.gov.in) for language processing tasks. All scripts use curl to send HTTP requests and share a common authentication mechanism via a centralized `.env` file.

**Supported Languages**: Hindi (hi) and others supported by Bhashini services.

## Setup

### 1. Prerequisites

- `curl` command-line tool
- `bash` or `sh` shell
- Valid Bhashini API token

### 2. Configuration

Create a `.env` file in this directory with your Bhashini authentication token:

```bash
BHASHINI_TOKEN=your_api_token_here
```

The `.env` file is git-ignored for security. Never commit credentials to version control.

### 3. File Structure

```
bhashini-api-call/
├── README.md                 # This file
├── .env                      # Configuration (git-ignored)
├── .gitignore               # Git ignore rules
├── auth_reader.sh           # Shared authentication reader
├── asr.sh                   # Automatic Speech Recognition
├── asr2.sh                  # ASR reference implementation
├── tts.sh                   # Text-to-Speech
└── tts2.sh                  # TTS reference implementation
```

## Usage

### Automatic Speech Recognition (ASR)

Convert audio to text in Hindi:

```bash
sh asr.sh
```

**Configuration in script**:
- Service ID: `ai4bharat/conformer-hi-gpu--t4`
- Audio format: Base64 encoded
- Language: Hindi (hi)
- Sample rate: 16000 Hz

### Text-to-Speech (TTS)

Convert Hindi text to speech:

```bash
sh tts.sh
```

**Configuration in script**:
- Service ID: `Bhashini/IITM/TTS`
- Input: Hindi text in `inputData.input[0].source`
- Gender: Female
- Sample rate: 8000 Hz

### Neural Machine Translation (NMT)

Translate text between languages (script template available).

## Authentication

All scripts use `auth_reader.sh` to load credentials:

1. Sources `auth_reader.sh` using `. "$(dirname "$0")/auth_reader.sh"`
2. Reads `BHASHINI_TOKEN` from `.env` file (relative to script location)
3. Validates token exists before making API calls
4. Passes token via `Authorization` header in curl requests

**Token lookup priority**: `BHASHINI_TOKEN`, `AUTH_TOKEN`, `TOKEN`, `API_TOKEN`

## API Details

**Endpoint**: `https://dhruva-api.bhashini.gov.in/services/inference/pipeline`

**Request Format**:
- Method: POST
- Content-Type: application/json
- Headers: `Authorization: <token>`

**Payload Structure**:
```json
{
  "pipelineTasks": [
    {
      "taskType": "asr|tts|nmt",
      "config": {
        "language": { "sourceLanguage": "hi" },
        "serviceId": "service-specific-id"
      }
    }
  ],
  "inputData": { }
}
```

## How It Works

### Script Flow

1. **Authentication Load**: Script sources `auth_reader.sh` which reads BHASHINI_TOKEN from `.env`
2. **Token Validation**: Checks if token exists and exits if missing
3. **API Request**: Uses curl to POST to the Bhashini API with:
   - Bearer token in Authorization header
   - JSON payload with task configuration
   - Audio data (for ASR) or text input (for TTS)
4. **Response**: Returns API response (processed data, audio, or error)

### Centralized Auth Pattern

Instead of duplicating credentials in each script, all authentication is handled by `auth_reader.sh`:

- Single `.env` file for all credentials
- Scripts use relative paths to locate auth_reader
- Supports multiple token key names for flexibility
- Easy to update credentials in one place

## Development & Testing

### Reference Implementations

- `asr2.sh` and `tts2.sh` are reference implementations with hardcoded tokens
- Use these for comparison when troubleshooting script behavior
- Production scripts (`asr.sh`, `tts.sh`) use centralized auth via `auth_reader.sh`

### Testing a Script

Run a script to see curl output and API response:

```bash
sh asr.sh    # Returns API response (audio or error)
sh tts.sh    # Returns text or audio as configured
```

**Expected behaviors**:
- Success: API returns processed data or audio
- Auth error: "Unauthorized" or "Invalid token"
- Format error: "Internal Server Error" with invalid config

## Security Practices

- ✅ `.env` is git-ignored (credentials never committed)
- ✅ Centralized auth reader prevents credential duplication
- ✅ Relative path references (`$(dirname "$0")`) work in any directory
- ✅ Token validation before API calls (early error detection)
- ✅ No sensitive data in script files

## Common Issues

| Issue | Cause | Fix |
|-------|-------|-----|
| "Error: no auth token available" | `.env` file missing or `BHASHINI_TOKEN` not set | Create `.env` with valid token |
| "Unauthorized" response | Invalid or expired token | Check `.env` file and token value |
| "Internal Server Error" | Invalid payload or service configuration | Verify serviceId and config parameters |
| Script not found | File not in PATH | Use `sh ./asr.sh` or `./asr.sh` from repo directory |
| Permission denied | File not executable | Run `chmod +x *.sh` |

## Contributing

To add a new language task script:

1. Create your script file (e.g., `mytask.sh`) with this template:
   ```bash
   #!/usr/bin/env sh
   
   # Source common auth reader to load BHASHINI_TOKEN
   . "$(dirname "$0")/auth_reader.sh"
   
   if [ -z "${BHASHINI_TOKEN:-}" ]; then
     echo "Error: no auth token available. Ensure .env contains BHASHINI_TOKEN." >&2
     exit 1
   fi
   
   curl --location 'https://dhruva-api.bhashini.gov.in/services/inference/pipeline' \
     --header "Authorization: $BHASHINI_TOKEN" \
     --header 'Content-Type: application/json' \
     --data '{ ... }'
   ```

2. Add token validation check
3. Build curl command with proper Bhashini payload format
4. Test against API
5. Update this README with usage instructions

## References

- [Bhashini Dhruva API Documentation](https://dhruva-api.bhashini.gov.in)
- Supported language codes and service IDs: Check Bhashini documentation
- API response formats: Service-specific (audio for ASR/TTS, text for NMT)

## License

Add license information if needed.
