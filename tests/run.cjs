const fs = require('node:fs')
const path = require('node:path')
const os = require('node:os')
const { spawnSync } = require('node:child_process')
const assert = require('node:assert/strict')
const root = path.dirname(__dirname)
const profile = process.argv[2] || 'all'
assert(['all', 'commands', 'poll', 'routing', 'parse'].includes(profile))
const filePath = path.resolve(process.argv[3] || path.join(root, 'syncPlayer.brs'))
const source = fs.readFileSync(filePath, 'utf8')

function routine(name, kind = 'function') {
  const start = source.indexOf(kind + ' ' + name + '(')
  const end = source.indexOf('end ' + kind, start)
  assert(start >= 0 && end > start, 'Missing routine ' + name)
  return source.slice(start, end + ('end ' + kind).length)
}

// Keep the player logic intact. Substitute host equivalents for missing device APIs.
const commands = profile !== 'routing' && profile !== 'parse'
const poll = profile === 'all' || profile === 'poll'
const routing = profile === 'routing' || profile === 'all'
let tests = fs.readFileSync(path.join(__dirname, 'audio.brs'), 'utf8')
if (!commands) tests = tests.replace(/ p.config = ParseJSON[\s\S]*?(?= p.configPoller =)/, '')
if (!poll) tests = tests.replace(/ p.configPoller =[\s\S]*?(?= configureAudioOutputs\(p,invalid\))/, '')
if (!routing) tests = tests.replace(/ configureAudioOutputs\(p,invalid\)[\s\S]*?(?= print "PASS")/, '')
const program = [
  commands && routine('audioNumber'),
  poll && routine('configPoller')
    // brs does not implement the BrightSign associative array enumerator.
    .replace(/data.reset\(\)\s+while data.isNext\(\)\s+key = data.next\(\)/, 'for each key in data')
    .replace('end while', 'end for')
    .replace('WriteAsciiFile("config.json",FormatJSON(data))', 'm.saved = FormatJSON(data)'),
  commands && routine('updateConfig').replace('WriteAsciiFile("config.json", json)', 'm.saved = json'),
  commands && routine('handleCommand').replaceAll('.tokenize(', '.split('),
  routing && routine('configureAudioOutputs', 'sub')
    .replace('CreateObject("roAudioOutput", outputNames)', 'mockOutput(outputNames)')
    .replace('CreateObject("roAudioOutput", outputName)', 'mockOutput(outputName)'),
  tests,
].filter(Boolean).join('\n')

const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'player-tests-'))
const file = path.join(dir, 'audio.brs')
try {
  if (profile === 'all' || profile === 'parse') {
    const parse = spawnSync(path.join(__dirname, 'node_modules/.bin/brs'), [filePath], {
      cwd: dir, encoding: 'utf8', timeout: 15000,
    })
    assert.equal(parse.status, 0, parse.stderr)
    assert.equal((parse.stdout + parse.stderr).replaceAll("WARNING: 'Library' statement implemented as no-op", '').trim(), '')
  }
  fs.writeFileSync(file, program)
  const result = spawnSync(path.join(__dirname, 'node_modules/.bin/brs'), [file], {
    cwd: dir, encoding: 'utf8', timeout: 15000,
  })
  if (result.error) throw result.error
  console.log(result.stdout)
  assert.equal(result.status, 0, result.stderr)
  assert.equal(result.stderr, '')
  assert.doesNotMatch(result.stdout, /FAIL/)
  assert.match(result.stdout, /PASS\s*$/)
} finally {
  if (fs.existsSync(file)) fs.unlinkSync(file)
  fs.rmdirSync(dir)
}
