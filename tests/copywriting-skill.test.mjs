import {test} from 'node:test';
import assert from 'node:assert/strict';
import {readFile,mkdtemp,rm,access} from 'node:fs/promises';
import {tmpdir} from 'node:os';
import path from 'node:path';
import {inflateRawSync} from 'node:zlib';
import {skills,filterSkills} from '../data.js';
import {buildSite} from '../scripts/build-site.mjs';

const skill=skills.find(item=>item.id==='copywriting-master');
const sourceURL=new URL(`../${skill.source.slice(2)}`,import.meta.url);
const zipRoot='localized-copy-image-prompt';
const packageFiles=[
  'SKILL.md',
  'scripts/prepare_copy_inputs.ps1',
  'scripts/finalize_copy_output.ps1',
];

const normalize=buf=>buf.toString('utf8').replaceAll('\r\n','\n');

test('Localized Copy & Nano 3 Skill documents all phases, typography architecture, cover, and scripts',async()=>{
  assert.ok(skill,'copywriting-master exists in data.js');
  const source=normalize(await readFile(sourceURL)).trim();
  assert.match(source,/^---\nname: localized-copy-image-prompt\n/);
  for(const token of ['Phase 0','Phase 1','Phase 2','Phase 3','nano3','五级视觉层级','exact_size_pass'])assert.ok(source.includes(token),token);
  assert.deepEqual(filterSkills(skills,'design','文案本地化').map(item=>item.id),[skill.id]);
  assert.ok(skill.prompt.includes('$localized-copy-image-prompt'));
  for(const file of packageFiles)await access(new URL(file,sourceURL));
  await access(new URL(`../public/covers/${skill.id}.svg`,import.meta.url));
});

test('Localized Copy downloadable ZIP contains every bundled Skill file under localized-copy-image-prompt/',async()=>{
  const archive=await readFile(new URL(`../${skill.download.slice(2)}`,import.meta.url));
  const end=archive.lastIndexOf(Buffer.from([0x50,0x4b,0x05,0x06]));
  assert.ok(end>=0,'ZIP end record exists');
  const count=archive.readUInt16LE(end+10),files=new Map();
  let position=archive.readUInt32LE(end+16);
  for(let index=0;index<count;index++){
    assert.equal(archive.readUInt32LE(position),0x02014b50);
    const method=archive.readUInt16LE(position+10),size=archive.readUInt32LE(position+20);
    const nameLength=archive.readUInt16LE(position+28),extra=archive.readUInt16LE(position+30),comment=archive.readUInt16LE(position+32);
    const name=archive.subarray(position+46,position+46+nameLength).toString('utf8');
    const local=archive.readUInt32LE(position+42);
    assert.equal(archive.readUInt32LE(local),0x04034b50);
    const dataStart=local+30+archive.readUInt16LE(local+26)+archive.readUInt16LE(local+28);
    const compressed=archive.subarray(dataStart,dataStart+size);
    assert.ok(method===0||method===8,'standard ZIP compression');
    if(!name.endsWith('/'))files.set(name,method===8?inflateRawSync(compressed):compressed);
    position+=46+nameLength+extra+comment;
  }
  assert.deepEqual([...files.keys()].sort(),packageFiles.map(file=>`${zipRoot}/${file}`).sort());
  for(const file of packageFiles){
    assert.equal(normalize(files.get(`${zipRoot}/${file}`)),normalize(await readFile(new URL(file,sourceURL))),file);
  }
});

test('Pages build includes the complete Localized Copy Skill, cover, and ZIP',async()=>{
  const destination=await mkdtemp(path.join(tmpdir(),'yuli-copy-skill-test-'));
  try{
    await buildSite(destination);
    assert.equal(await readFile(path.join(destination,skill.source.slice(2)),'utf8'),await readFile(sourceURL,'utf8'));
    assert.deepEqual(await readFile(path.join(destination,skill.download.slice(2))),await readFile(new URL(`../${skill.download.slice(2)}`,import.meta.url)));
    await access(path.join(destination,'public/covers',`${skill.id}.svg`));
    for(const file of packageFiles)await access(path.join(destination,'public/skills',skill.id,file));
  }finally{await rm(destination,{recursive:true,force:true});}
});
