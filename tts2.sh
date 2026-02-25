curl --location 'https://dhruva-api.bhashini.gov.in/services/inference/pipeline' \
--header 'Accept: /' \
--header 'Authorization: <your-auth-key-here>' \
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
                "source": "दुनिया को हिटलर के ‘होलोकास्ट’ के लिए नहीं, बीथोवन की ‘सिम्फ़नी’ के लिए याद रखा जाना चाहिए।"
            }
        ]
    }
}'