function getTimeText(date) {
  const text = date.toLocaleTimeString('en-US', {
    timeZone: 'America/New_York',
    hourCycle: 'h23',
    hour: '2-digit',
    minute: '2-digit',
  });
  return text;
}

module.exports = { getTimeText };
