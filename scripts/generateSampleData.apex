// =============================================================
// Generate Sample Data: PM Users, Sponsor Accounts, Projects
// =============================================================

// --- 1. Create Project Manager Users ---
Id stdProfileId  = [SELECT Id FROM Profile WHERE Name = 'Standard User'          LIMIT 1].Id;
Id platProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard Platform User' LIMIT 1].Id;
String orgId = UserInfo.getOrganizationId().left(15);

List<User> pmUsers = new List<User>{
    new User(FirstName='Sarah',   LastName='Mitchell',
             Email='sarah.mitchell@pmtest.example',
             Username='sarah.mitchell.' + orgId + '@pmtest.invalid',
             Alias='smitch',  CommunityNickname='smitchpm1',
             TimeZoneSidKey='America/New_York',    LocaleSidKey='en_US',
             EmailEncodingKey='UTF-8', LanguageLocaleKey='en_US', ProfileId=stdProfileId),
    new User(FirstName='James',   LastName='Rodriguez',
             Email='james.rodriguez@pmtest.example',
             Username='james.rodriguez.' + orgId + '@pmtest.invalid',
             Alias='jrod',    CommunityNickname='jrodpm2',
             TimeZoneSidKey='America/Chicago',     LocaleSidKey='en_US',
             EmailEncodingKey='UTF-8', LanguageLocaleKey='en_US', ProfileId=platProfileId),
    new User(FirstName='Emily',   LastName='Chen',
             Email='emily.chen@pmtest.example',
             Username='emily.chen.' + orgId + '@pmtest.invalid',
             Alias='echen',   CommunityNickname='echenpm3',
             TimeZoneSidKey='America/Los_Angeles', LocaleSidKey='en_US',
             EmailEncodingKey='UTF-8', LanguageLocaleKey='en_US', ProfileId=platProfileId),
    new User(FirstName='Marcus',  LastName='Thompson',
             Email='marcus.thompson@pmtest.example',
             Username='marcus.thompson.' + orgId + '@pmtest.invalid',
             Alias='mthomps', CommunityNickname='mthomppm4',
             TimeZoneSidKey='America/Denver',      LocaleSidKey='en_US',
             EmailEncodingKey='UTF-8', LanguageLocaleKey='en_US', ProfileId=platProfileId)
};
insert pmUsers;

Id existingUserId = [SELECT Id FROM User WHERE Name = 'User User' LIMIT 1].Id;
List<Id> pmIds = new List<Id>{ existingUserId,
    pmUsers[0].Id, pmUsers[1].Id, pmUsers[2].Id, pmUsers[3].Id };

// --- 2. Create Sponsor Accounts (30) ---
List<String> acctNames = new List<String>{
    'Apex Technologies','BlueSky Innovations','Cornerstone Capital',
    'Delta Dynamics','Evergreen Solutions','Frontier Systems',
    'GlobalNet Partners','Horizon Ventures','Integral Health',
    'Jade Consulting','Kinetic Energy Corp','Luminary Media',
    'Meridian Financial','Nexus Digital','Olympus Pharma',
    'Pinnacle Logistics','Quantum Analytics','RedRock Manufacturing',
    'Stellar Education','Titan Construction','Unity Insurance',
    'Vanguard Retail','Westbrook Holdings','Xenith Aerospace',
    'Yellowstone Ag','Zenith Networks','Atlas Group',
    'Broadfield Services','Crestview Media','Dawson Industries'
};
List<String> acctIndustries = new List<String>{
    'Technology','Technology','Finance','Technology','Consulting',
    'Technology','Consulting','Finance','Healthcare','Consulting',
    'Energy','Media','Finance','Technology','Healthcare',
    'Transportation','Technology','Manufacturing','Education','Construction',
    'Insurance','Retail','Finance','Transportation','Agriculture',
    'Technology','Consulting','Consulting','Media','Manufacturing'
};
List<String> cities  = new List<String>{'New York','San Francisco','Chicago','Austin','Seattle','Boston','Denver','Atlanta','Miami','Dallas'};
List<String> states  = new List<String>{'NY','CA','IL','TX','WA','MA','CO','GA','FL','TX'};

List<Account> accounts = new List<Account>();
for(Integer i = 0; i < acctNames.size(); i++){
    accounts.add(new Account(
        Name           = acctNames[i],
        Industry       = acctIndustries[i],
        Phone          = '(555) ' + String.valueOf(200 + i) + '-' + String.valueOf(1000 + i * 13).right(4),
        BillingCity    = cities[Math.mod(i, 10)],
        BillingState   = states[Math.mod(i, 10)],
        BillingCountry = 'USA'
    ));
}
insert accounts;
List<Id> acctIds = new List<Id>();
for(Account a : accounts) acctIds.add(a.Id);

// --- 3. Geo locations: 20 US cities (lat, long) ---
// Each project gets one of these so the bubble chart has real geographic spread
List<Decimal> lats = new List<Decimal>{
    40.7128,  // New York, NY
    34.0522,  // Los Angeles, CA
    41.8781,  // Chicago, IL
    29.7604,  // Houston, TX
    33.4484,  // Phoenix, AZ
    39.9526,  // Philadelphia, PA
    29.4241,  // San Antonio, TX
    32.7157,  // San Diego, CA
    32.7767,  // Dallas, TX
    37.3382,  // San Jose, CA
    30.2672,  // Austin, TX
    30.3322,  // Jacksonville, FL
    37.7749,  // San Francisco, CA
    35.2271,  // Charlotte, NC
    39.7684,  // Indianapolis, IN
    39.9612,  // Columbus, OH
    39.7392,  // Denver, CO
    36.1627,  // Nashville, TN
    35.4676,  // Oklahoma City, OK
    36.1540   // Las Vegas, NV
};
List<Decimal> lngs = new List<Decimal>{
    -74.0060, // New York, NY
    -118.2437,// Los Angeles, CA
    -87.6298, // Chicago, IL
    -95.3698, // Houston, TX
    -112.0740,// Phoenix, AZ
    -75.1652, // Philadelphia, PA
    -98.4936, // San Antonio, TX
    -117.1611,// San Diego, CA
    -96.7970, // Dallas, TX
    -121.8863,// San Jose, CA
    -97.7431, // Austin, TX
    -81.6557, // Jacksonville, FL
    -122.4194,// San Francisco, CA
    -80.8431, // Charlotte, NC
    -86.1581, // Indianapolis, IN
    -82.9988, // Columbus, OH
    -104.9903,// Denver, CO
    -86.7816, // Nashville, TN
    -97.5164, // Oklahoma City, OK
    -115.2527 // Las Vegas, NV
};

// --- 4. Generate 500 Project Records ---
List<String> depts    = new List<String>{'IT','Marketing','Operations','Finance','HR','Legal','Sales','Product','Infrastructure','Security'};
List<String> actions  = new List<String>{'Implementation','Upgrade','Migration','Optimization','Rollout','Deployment','Development','Launch','Redesign','Integration','Transformation','Modernization'};
List<String> subjects = new List<String>{'CRM','ERP','Cloud Platform','Customer Portal','Data Warehouse','Network','Mobile Application','Analytics Dashboard','Training Program','Reporting Suite','Security Framework','Compliance System','Brand Identity','Corporate Website','API Gateway'};
List<String> phases   = new List<String>{'','Phase 1','Phase 2','Phase 3','- FY2023','- FY2024','- FY2025','Initiative','Program'};

List<String> descriptions = new List<String>{
    'Modernize core business systems and improve operational efficiency across all departments. Stakeholders identified; requirements gathering complete. Business case approved by executive committee.',
    'Strategic initiative to enhance customer-facing capabilities and drive revenue growth. Cross-functional team assembled; executive sponsorship confirmed. KPIs and success metrics established.',
    'Critical infrastructure upgrade to support company growth and scalability requirements. Technical specifications approved by architecture review board. Vendor RFP process completed.',
    'Compliance-driven initiative ensuring regulatory alignment and risk mitigation. Legal and compliance teams actively involved throughout the lifecycle. External auditor engaged for validation.',
    'Digital transformation effort to streamline workflows and reduce manual processing time by 40%. Change management plan developed; communication strategy underway. Training curriculum drafted.',
    'Capacity expansion project responding to 35% increase in business demand. Resource planning finalized; vendor contracts in negotiation. Parallel development tracks organized.',
    'Process reengineering initiative to eliminate bottlenecks and reduce cycle times across the value chain. Current-state analysis complete; future-state design approved. Quick wins identified for early delivery.',
    'Technology refresh replacing end-of-life systems with modern cloud-based solutions. Migration strategy approved; rollback plan documented. Data archival completed prior to cutover.',
    'Customer experience improvement initiative based on NPS feedback and competitive analysis. UX design and prototyping complete. User acceptance testing cohort recruited.',
    'Cost reduction program targeting $2M in annual operational savings through automation and vendor consolidation. ROI analysis shows 14-month payback period. Finance sign-off received.'
};

List<String> notes = new List<String>{
    'Weekly status calls scheduled Tuesdays 10am. Budget approved in Q1 planning cycle. Key risk: vendor delivery timelines may compress UAT window. Contingency plan documented.',
    'Steering committee meets monthly. Data migration dependency must resolve before Phase 2 kickoff. Resource contention with concurrent ERP project being managed by PMO.',
    'Parallel workstreams active: data migration, integration testing, and end-user training. Sponsor: VP Operations. Next milestone: UAT sign-off scheduled for end of month.',
    'Change freeze in effect Dec 15 - Jan 5. 15% contingency budget reserved. Third-party security audit scheduled at project completion. Lessons learned template prepared.',
    'Two key team members transitioning; knowledge transfer 75% complete. Revised timeline approved by PMO with two-week buffer added. Customer communications drafted and reviewed.',
    'Vendor prototype reviewed; feedback incorporated into sprint backlog. Security review pending architecture sign-off. Accessibility audit and performance benchmarking scheduled.',
    'Budget variance +8% due to approved scope additions. CCB meeting documented in project log. Documentation 85% complete; remaining items scheduled for final sprint.',
    'All test environments configured and stable. Performance benchmarks met. Stakeholder demo scheduled; final go-live decision pending business readiness confirmation.',
    'Project on track per latest status report. Risk register updated weekly; two risks closed this period. Issues log reviewed in daily standups. Scope baseline locked.',
    'Post-go-live stabilization complete. Benefits realization tracking initiated — early indicators positive. Support handover completed; project formally closed with sponsor sign-off.'
};

Date today = Date.today();
List<Project__c> projects = new List<Project__c>();

for(Integer i = 0; i < 500; i++){

    // Status — realistic distribution: 15% Planning, 35% In Progress, 10% On Hold, 30% Completed, 10% Cancelled
    Integer sBucket = Math.mod(i * 7 + 3, 100);
    String status;
    if     (sBucket < 15) status = 'Planning';
    else if(sBucket < 50) status = 'In Progress';
    else if(sBucket < 60) status = 'On Hold';
    else if(sBucket < 90) status = 'Completed';
    else                  status = 'Cancelled';

    // Priority — High 30% / Medium 50% / Low 20%
    Integer pBucket = Math.mod(i * 11 + 5, 10);
    String priority;
    if     (pBucket < 3) priority = 'High';
    else if(pBucket < 8) priority = 'Medium';
    else                 priority = 'Low';

    // Percent complete — correlated with status
    Integer pct;
    if     (status == 'Planning')    pct = Math.mod(i * 11, 16);
    else if(status == 'In Progress') pct = 10 + Math.mod(i * 17, 76);
    else if(status == 'On Hold')     pct = 5  + Math.mod(i * 13, 71);
    else if(status == 'Completed')   pct = 100;
    else                             pct = 5  + Math.mod(i * 19, 86);

    // Dates
    Integer startDaysAgo;
    Integer durationDays;
    if(status == 'Planning'){
        startDaysAgo = -(Math.mod(i * 5, 60));
        durationDays  = 90 + Math.mod(i * 7, 271);
    } else if(status == 'Completed'){
        durationDays  = 60  + Math.mod(i * 11, 301);
        startDaysAgo  = durationDays + Math.mod(i * 3, 180);
    } else if(status == 'Cancelled'){
        durationDays  = 60  + Math.mod(i * 13, 241);
        startDaysAgo  = 30  + Math.mod(i * 7, 365);
    } else {
        startDaysAgo  = 30  + Math.mod(i * 9, 331);
        durationDays  = startDaysAgo + 30 + Math.mod(i * 7, 211);
    }

    Date startDate = today.addDays(-startDaysAgo);
    Date endDate   = startDate.addDays(durationDays);

    // Budget — scaled to priority
    Decimal budget;
    Integer bBucket = Math.mod(i * 31, 100);
    if(priority == 'High'){
        if     (bBucket < 20) budget = 500000  + (Math.mod(i * 47, 41) * 100000);
        else if(bBucket < 70) budget = 150000  + (Math.mod(i * 37, 36) * 10000);
        else                  budget = 50000   + (Math.mod(i * 43, 11) * 10000);
    } else if(priority == 'Medium'){
        if     (bBucket < 15) budget = 300000  + (Math.mod(i * 53, 28) * 100000);
        else if(bBucket < 65) budget = 75000   + (Math.mod(i * 41, 23) * 10000);
        else                  budget = 20000   + (Math.mod(i * 29,  6) * 10000);
    } else {
        budget = 10000 + (Math.mod(i * 23, 16) * 5000);
    }

    // Actual cost — realistic variance patterns
    // ~20% over budget, ~60% under budget, ~20% on target
    Decimal actualCost;
    Integer costBucket = Math.mod(i * 41, 10);
    if(status == 'Planning'){
        // No spend yet for planning projects
        actualCost = budget * (Decimal)(Math.mod(i * 7, 15)) / 100;
    } else if(status == 'Completed'){
        if     (costBucket < 2) actualCost = budget * 1.05 + (Math.mod(i * 53, 20) * budget / 100); // 5-25% over
        else if(costBucket < 8) actualCost = budget * (Decimal)(75 + Math.mod(i * 13, 25)) / 100;   // 75-100%
        else                    actualCost = budget * (Decimal)(100 + Math.mod(i * 11, 15)) / 100;   // right at budget
    } else {
        // In Progress / On Hold / Cancelled — partial spend correlated to % complete
        Decimal spendRatio = (Decimal)pct / 100;
        if     (costBucket < 2) actualCost = budget * spendRatio * (Decimal)(110 + Math.mod(i * 17, 20)) / 100; // over
        else if(costBucket < 7) actualCost = budget * spendRatio * (Decimal)(80  + Math.mod(i * 11, 20)) / 100;  // under
        else                    actualCost = budget * spendRatio;
    }
    actualCost = actualCost.setScale(2);

    // Scope change count (0-8, skewed low: ~60% have 0-1, ~25% have 2-3, ~15% have 3+)
    Integer scopeChanges;
    Integer scBucket = Math.mod(i * 37, 10);
    if     (scBucket < 3) scopeChanges = 0;
    else if(scBucket < 6) scopeChanges = 1;
    else if(scBucket < 8) scopeChanges = 2 + Math.mod(i * 3, 2);
    else                  scopeChanges = 4 + Math.mod(i * 7, 5);

    // Derived health flags
    Boolean behindSchedule = (status != 'Completed' && status != 'Cancelled' && today > endDate);
    Boolean overBudget     = (actualCost > budget);
    Boolean scopeExceeded  = (scopeChanges >= 3);

    // Name
    String dept     = depts[Math.mod(i,        depts.size())];
    String subject  = subjects[Math.mod(i * 7, subjects.size())];
    String action   = actions[Math.mod(i * 3,  actions.size())];
    String phase    = phases[Math.mod(i * 11,  phases.size())];
    String projName = dept + ': ' + subject + ' ' + action + (String.isNotBlank(phase) ? ' ' + phase : '');
    if(projName.length() > 80) projName = projName.left(80);

    // Geo — cycle through 20 city coordinates
    Integer geoIdx = Math.mod(i * 3 + Math.mod(i, 7), 20);

    projects.add(new Project__c(
        Name                = projName,
        Status__c           = status,
        Priority__c         = priority,
        Percent_Complete__c = pct,
        Start_Date__c       = startDate,
        End_Date__c         = endDate,
        Budget__c           = budget,
        Actual_Cost__c      = actualCost,
        Scope_Change_Count__c = scopeChanges,
        Behind_Schedule__c  = behindSchedule,
        Over_Budget__c      = overBudget,
        Scope_Exceeded__c   = scopeExceeded,
        Latitude__c         = lats[geoIdx],
        Longitude__c        = lngs[geoIdx],
        Project_Manager__c  = pmIds[Math.mod(i,           pmIds.size())],
        Sponsor__c          = acctIds[Math.mod(i * 3 + 1, acctIds.size())],
        Description__c      = descriptions[Math.mod(i,    descriptions.size())],
        Notes__c            = notes[Math.mod(i * 3,       notes.size())]
    ));
}

insert projects;

// Summary counts for verification
Integer behindCount  = 0; Integer overCount = 0; Integer scopeCount = 0;
for(Project__c p : projects){
    if(p.Behind_Schedule__c) behindCount++;
    if(p.Over_Budget__c)     overCount++;
    if(p.Scope_Exceeded__c)  scopeCount++;
}

System.debug('SUCCESS — Users: 4 | Accounts: 30 | Projects: ' + projects.size());
System.debug('Behind Schedule: ' + behindCount + ' | Over Budget: ' + overCount + ' | Scope Exceeded: ' + scopeCount);
