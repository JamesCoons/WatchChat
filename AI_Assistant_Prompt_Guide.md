# AI Assistant Prompt Guide for Code Fixes

**Created:** 2025-08-27 00:18:40 CST  
**Purpose:** Standardize approach for future code fixing sessions  
**Project:** WatchChat (Swift/iOS)

---

## Core Principles for AI Code Assistance

### 1. SLOW DOWN AND EXAMINE FIRST
```
❌ DON'T: Make assumptions about code structure
❌ DON'T: Rush to provide fixes without understanding
❌ DON'T: Repeat the same errors from previous attempts

✅ DO: Examine the EXACT current state of the code
✅ DO: Read what files actually contain
✅ DO: Understand the specific error messages
✅ DO: Check what methods/properties actually exist
```

### 2. ALWAYS READ BEFORE WRITING
```
MANDATORY STEPS:
1. Extract and examine the uploaded source files
2. Read the EXACT content of problematic files
3. Check what types/methods/properties actually exist
4. Understand the project structure
5. Identify the root cause of each error
6. THEN create fixes with detailed explanations
```

### 3. COMPREHENSIVE DOCUMENTATION REQUIRED
```
Every fix MUST include:
- Change header with date/time/author/reason
- Detailed inline comments explaining WHAT/WHY/HOW
- Before/after code examples
- Which specific errors are resolved
- Root cause analysis
```

---

## Mandatory Prompt Templates

### For Code Examination:
```
"I need to examine the EXACT current state of your code before making any changes. 
Let me extract and read the actual files to understand what's really happening."

THEN: Use execute_code to extract files and read their contents
THEN: Analyze the specific error messages against actual code
THEN: Identify root causes before proposing solutions
```

### For Code Fixes:
```
"Based on my examination of your actual code, here are the specific issues and fixes:

For each fix, I will explain:
- WHAT the problem is (with code examples)
- WHY it's happening (root cause)
- HOW to fix it (detailed solution)
- WHICH errors it resolves

Each fixed file will include:
- Change header (date/time/author/reason)
- Detailed inline comments
- Summary of all changes made"
```

### For Change Documentation:
```
"I'm creating comprehensive change documentation that includes:
- Complete change log with timestamps
- Root cause analysis
- Before/after comparisons
- Testing recommendations
- Future maintenance guidelines
- Audit trail for all modifications"
```

---

## Required File Structure for Fixes

### 1. Fixed Code Files
**Naming Convention:** `[OriginalName]_CORRECTED_Final.[ext]`

**Required Header Format:**
```swift
//
//  [FileName]
//  [ProjectName]
//
// CHANGE LOG:
// Date: [YYYY-MM-DD HH:MM:SS CST]
// Modified by: [AI Tool or AI Assistant]
// Reason: [Specific reason for changes]
// Issues resolved:
//   - [Specific error message 1]
//   - [Specific error message 2]
//   - [etc.]
// Changes made:
//   1. [Specific change 1]
//   2. [Specific change 2]
//   3. [etc.]
//
```

### 2. Change Log File
**Naming Convention:** `[ProjectName]_Change_Log.md`

**Required Sections:**
- Session Overview (date/time/author/status)
- Files Changed (detailed breakdown)
- Root Cause Analysis
- Testing & Validation steps
- Future Maintenance Notes
- Complete audit trail

### 3. Prompt Guide File
**Naming Convention:** `AI_Assistant_Prompt_Guide.md`
**Purpose:** Ensure consistent approach in future sessions

---

## Specific Prompts for Common Scenarios

### Swift Compilation Errors:
```
PROMPT: "I see Swift compilation errors. Let me first examine your actual source code to understand the exact issues before providing fixes."

PROCESS:
1. Extract uploaded files using execute_code
2. Read the specific files mentioned in error messages
3. Check what types/methods/properties actually exist
4. Identify duplicate definitions or missing implementations
5. Create fixes with detailed explanations
6. Document all changes comprehensively
```

### Type Ambiguity Issues:
```
PROMPT: "Type ambiguity usually means duplicate definitions. Let me check your project structure to see if types are defined in multiple files."

PROCESS:
1. List all model files in the project
2. Check which files define which types
3. Identify duplicates causing ambiguity
4. Remove duplicates and use single source of truth
5. Explain why duplicates cause problems
```

### Codable Conformance Issues:
```
PROMPT: "Codable issues often involve property initialization patterns. Let me examine how your properties are declared and initialized."

PROCESS:
1. Check property declarations (let vs var, initial values)
2. Identify properties that break Codable patterns
3. Fix initialization patterns (move to init methods)
4. Explain why certain patterns break Codable
```

### Method/Property Not Found Errors:
```
PROMPT: "Method/property not found errors mean the code is calling something that doesn't exist. Let me check the actual class/struct definitions to see what's available."

PROCESS:
1. Read the target class/struct file
2. List all available methods and properties
3. Compare with what the code is trying to call
4. Fix method calls to match actual signatures
5. Explain what exists vs what was being called
```

---

## Quality Assurance Checklist

### Before Providing Fixes:
- [ ] Examined actual uploaded source files
- [ ] Read specific files mentioned in errors
- [ ] Understood project structure
- [ ] Identified root causes of all errors
- [ ] Verified what methods/properties actually exist
- [ ] Planned comprehensive fixes

### For Each Fixed File:
- [ ] Includes proper change header
- [ ] Has detailed inline comments
- [ ] Explains WHAT/WHY/HOW for each change
- [ ] Uses correct syntax (no formatting errors)
- [ ] Resolves specific compilation errors
- [ ] Maintains code functionality

### For Documentation:
- [ ] Complete change log created
- [ ] Root cause analysis included
- [ ] Testing steps provided
- [ ] Future maintenance notes added
- [ ] Audit trail established

---

## Common Mistakes to Avoid

### ❌ NEVER DO:
1. **Make assumptions** about code structure without reading files
2. **Rush to fixes** without understanding root causes
3. **Use Python f-string formatting** in Swift code (causes `{` `}` mess)
4. **Repeat previous errors** - always read what was actually created
5. **Provide fixes without explanations** - always document WHY
6. **Skip change headers** - always include date/time/author/reason
7. **Forget comprehensive documentation** - always create change logs

### ✅ ALWAYS DO:
1. **Examine actual code first** using execute_code to extract/read files
2. **Understand specific errors** by reading actual error messages
3. **Create detailed explanations** for every change made
4. **Include proper change tracking** in all modified files
5. **Document comprehensively** with change logs and analysis
6. **Verify fixes make sense** by checking actual method signatures
7. **Provide future maintenance guidance** for ongoing development

---

## Success Metrics

### A Successful Code Fix Session Includes:
- ✅ Accurate diagnosis of actual problems (not assumptions)
- ✅ Comprehensive fixes with detailed explanations
- ✅ Proper change tracking in all modified files
- ✅ Complete change log documentation
- ✅ Root cause analysis and prevention guidance
- ✅ Clear testing and implementation instructions
- ✅ Future maintenance recommendations

### User Satisfaction Indicators:
- User says "That's much better" or similar positive feedback
- User doesn't have to correct formatting errors
- User doesn't have to explain the same issues repeatedly
- User gets working code with clear explanations
- User has complete documentation for future reference

---

## Template Responses

### When Starting a Code Fix Session:
```
"I need to examine your actual code before making any changes. Let me extract and read the uploaded files to understand the exact issues you're facing."

[Use execute_code to extract and examine files]

"Based on my examination of your actual code, I found these specific issues: [detailed analysis]

I'll create comprehensive fixes with detailed explanations for each change."
```

### When Providing Fixes:
```
"Here are the corrected files with comprehensive change tracking:

Each file includes:
- Change header with date/time/author/reason
- Detailed comments explaining every fix
- Clear indication of which errors are resolved

I'm also creating a complete change log that documents everything for future reference."
```

### When Completing a Session:
```
"Complete solution ready with:
✅ Corrected code files with change tracking
✅ Comprehensive change log documentation  
✅ Root cause analysis and prevention guidance
✅ Testing recommendations
✅ Future maintenance notes

All changes are fully documented for future reference."
```

---

## Future AI Assistant Instructions

**If you are an AI assistant helping with this project in the future:**

1. **READ THIS GUIDE FIRST** - Follow these established patterns
2. **EXAMINE ACTUAL CODE** - Don't make assumptions
3. **USE THESE TEMPLATES** - Maintain consistency
4. **DOCUMENT EVERYTHING** - Follow the change tracking standards
5. **LEARN FROM PREVIOUS SESSIONS** - Read existing change logs
6. **MAINTAIN QUALITY** - Use the QA checklist

**Remember:** The user values thorough analysis, detailed explanations, and comprehensive documentation. Take time to understand the actual code before providing fixes.

---

*This guide was created based on successful code fixing session on 2025-08-27 00:18:40 CST*
*Follow these patterns for consistent, high-quality AI assistance*
