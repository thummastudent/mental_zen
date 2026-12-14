const language = require('@google-cloud/language');

let client = null;

async function getScore(text) {
  if (client === null) {
    client = new language.LanguageServiceClient();
  }
  const request = {
    document: { content: text, type: 'PLAIN_TEXT', languageCode: 'en' },
    encodingType: 'UTF8',
  };
  const result = await client.analyzeSentiment(request, { timeout: 10000 });
  return result[0].documentSentiment.score;
}

module.exports = { getScore };
