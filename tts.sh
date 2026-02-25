#!/usr/bin/env sh

# Source common auth reader to load BHASHINI_TOKEN
. "$(dirname "$0")/auth_reader.sh"

if [ -z "${BHASHINI_TOKEN:-}" ]; then
  echo "Error: no auth token available. Ensure .env contains BHASHINI_TOKEN." >&2
  exit 1
fi

curl --location 'https://dhruva-api.bhashini.gov.in/services/inference/pipeline' \
  --header 'Accept: /' \
  --header "Authorization: $BHASHINI_TOKEN" \
  --header 'Content-Type: application/json' \
  --data '{
    "pipelineTasks": [
        {
            "taskType": "tts",
            "config": {
                "language": {
                    "sourceLanguage": "hi"
                },
                "serviceId": "Bhashini/IITM/TTS",
                "gender": "female",
                "samplingRate": 8000
            }
        }
    ],
    "inputData": {
        "input": [
            {
                "source": "दुनिया को हिटलर के होलोकास्ट के लिए नहीं, बीथोवन की सिम्फनी के लिए याद रखा जाना चाहिए।"
            }
        ]
    }
}'
