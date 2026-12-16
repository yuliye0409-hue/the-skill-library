import {test} from 'node:test';
import assert from 'node:assert/strict';
import {skills,categories,workflows,filterSkills} from '../data.js';

test('all published Skills have unique IDs, complete content, and zero unbound samples',()=>{
  assert.equal(skills.length,6);
  assert.equal(skills.filter(skill=>skill.source).length,6);
  assert.equal(skills.filter(skill=>!skill.source).length,0);
  assert.equal(new Set(skills.map(skill=>skill.id)).size,skills.length);
  for(const skill of skills){
    assert.ok(categories.some(category=>category.id===skill.category));
    for(const key of ['title','subtitle','description','overview','prompt','takeaway','art','color','icon']) assert.ok(skill[key],`${skill.id}: ${key}`);
    assert.equal(skill.steps.length,4);
    assert.equal(skill.tags.length,2);
  }
});
test('category filtering returns expected records',()=>{
  assert.equal(filterSkills(skills).length,6);
  assert.equal(filterSkills(skills,'design').length,6);
});
test('search matches titles, English names, descriptions and tags',()=>{
  assert.equal(filterSkills(skills,'all','  FULL-CATEGORY BRAND ').length,1);
  assert.equal(filterSkills(skills,'all','全品类适配')[0].id,'brand-design-fullcase-workflow');
  assert.equal(filterSkills(skills,'all','文案本地化')[0].id,'copywriting-master');
  assert.equal(filterSkills(skills,'all','SKU 套版')[0].id,'ecommerce-sku-template-swap');
  assert.equal(filterSkills(skills,'all','不存在的词').length,0);
});
test('favorites and search are combined without modifying the input',()=>{
  const saved=['brand-design-fullcase-workflow','copywriting-master'];
  assert.equal(filterSkills(skills,'favorites','',saved).length,2);
  assert.equal(filterSkills(skills,'favorites','品牌',saved).length,1);
  assert.equal(filterSkills(skills,'favorites').length,0);
  assert.equal(skills.length,6);
});
test('all workflow steps resolve to existing published skills',()=>{
  assert.equal(workflows.length,2);
  for(const workflow of workflows){
    assert.equal(workflow.skills.length,3);
    workflow.skills.forEach(id=>assert.ok(skills.some(skill=>skill.id===id)));
  }
});
