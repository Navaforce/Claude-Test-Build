import { LightningElement, api, wire, track } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import reverseGeocode from '@salesforce/apex/GeocodingService.reverseGeocode';
import NAME_FIELD            from '@salesforce/schema/Project__c.Name';
import STATUS_FIELD          from '@salesforce/schema/Project__c.Status__c';
import PRIORITY_FIELD        from '@salesforce/schema/Project__c.Priority__c';
import PCT_COMPLETE_FIELD    from '@salesforce/schema/Project__c.Percent_Complete__c';
import BEHIND_SCHED_FIELD    from '@salesforce/schema/Project__c.Behind_Schedule__c';
import OVER_BUDGET_FIELD     from '@salesforce/schema/Project__c.Over_Budget__c';
import SCOPE_EXCEEDED_FIELD  from '@salesforce/schema/Project__c.Scope_Exceeded__c';
import END_DATE_FIELD        from '@salesforce/schema/Project__c.End_Date__c';
import START_DATE_FIELD      from '@salesforce/schema/Project__c.Start_Date__c';
import PM_NAME_FIELD         from '@salesforce/schema/Project__c.Project_Manager__r.Name';
import BUDGET_FIELD          from '@salesforce/schema/Project__c.Budget__c';
import ACTUAL_COST_FIELD     from '@salesforce/schema/Project__c.Actual_Cost__c';
import SCOPE_COUNT_FIELD     from '@salesforce/schema/Project__c.Scope_Change_Count__c';
import LAT_FIELD             from '@salesforce/schema/Project__c.Latitude__c';
import LON_FIELD             from '@salesforce/schema/Project__c.Longitude__c';

const FIELDS = [
    NAME_FIELD, STATUS_FIELD, PRIORITY_FIELD, PCT_COMPLETE_FIELD,
    BEHIND_SCHED_FIELD, OVER_BUDGET_FIELD, SCOPE_EXCEEDED_FIELD,
    END_DATE_FIELD, START_DATE_FIELD, PM_NAME_FIELD,
    BUDGET_FIELD, ACTUAL_COST_FIELD, SCOPE_COUNT_FIELD,
    LAT_FIELD, LON_FIELD
];

const ARC_CIRCUMFERENCE = 2 * Math.PI * 50;

export default class ProjectHealthBanner extends LightningElement {
    @api recordId;
    @track expanded = false;
    @track locationLabel = null;
    @track mapMarkers = null;
    @track mapModalOpen = false;
    @track googleMapsUrl = null;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredRecord({ data, error }) {
        this.record = { data, error };
        if (data) {
            const lat = getFieldValue(data, LAT_FIELD);
            const lon = getFieldValue(data, LON_FIELD);
            if (lat != null && lon != null) {
                this.mapMarkers = [{
                    location: { Latitude: lat, Longitude: lon },
                    title: getFieldValue(data, NAME_FIELD) || 'Project Location'
                }];
                this.googleMapsUrl = `https://www.google.com/maps?q=${lat},${lon}`;
                reverseGeocode({ latitude: lat, longitude: lon })
                    .then(result => { this.locationLabel = result || `${lat}, ${lon}`; })
                    .catch(() => { this.locationLabel = `${lat}, ${lon}`; });
            }
        }
    }

    toggleExpanded()   { this.expanded = !this.expanded; }
    openMapModal()     { this.mapModalOpen = true; }
    closeMapModal()    { this.mapModalOpen = false; }
    stopPropagation(e) { e.stopPropagation(); }

    get hasLocation()  { return this.mapMarkers != null; }
    get mapCenter()    { return this.mapMarkers ? this.mapMarkers[0].location : null; }

    get name()            { return getFieldValue(this.record.data, NAME_FIELD) || ''; }
    get status()          { return getFieldValue(this.record.data, STATUS_FIELD) || ''; }
    get priority()        { return getFieldValue(this.record.data, PRIORITY_FIELD) || ''; }
    get percentComplete() { return getFieldValue(this.record.data, PCT_COMPLETE_FIELD) || 0; }
    get behindSchedule()  { return !!getFieldValue(this.record.data, BEHIND_SCHED_FIELD); }
    get overBudget()      { return !!getFieldValue(this.record.data, OVER_BUDGET_FIELD); }
    get scopeExceeded()   { return !!getFieldValue(this.record.data, SCOPE_EXCEEDED_FIELD); }

    get projectManagerName() {
        return getFieldValue(this.record.data, PM_NAME_FIELD) || '—';
    }

    _fmtDate(raw) {
        if (!raw) return '—';
        const d = new Date(raw + 'T00:00:00');
        return d.toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
    }

    _fmtCurrency(val) {
        if (val == null) return '—';
        return new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD', maximumFractionDigits: 0 }).format(val);
    }

    get startDateFormatted()  { return this._fmtDate(getFieldValue(this.record.data, START_DATE_FIELD)); }
    get endDateFormatted()    { return this._fmtDate(getFieldValue(this.record.data, END_DATE_FIELD)); }
    get budgetFormatted()     { return this._fmtCurrency(getFieldValue(this.record.data, BUDGET_FIELD)); }
    get actualCostFormatted() { return this._fmtCurrency(getFieldValue(this.record.data, ACTUAL_COST_FIELD)); }
    get scopeChangeCount()    { return getFieldValue(this.record.data, SCOPE_COUNT_FIELD) ?? '—'; }

    get budgetDeltaFormatted() {
        const budget = getFieldValue(this.record.data, BUDGET_FIELD);
        const actual = getFieldValue(this.record.data, ACTUAL_COST_FIELD);
        if (budget == null || actual == null) return '—';
        const delta = budget - actual;
        const prefix = delta >= 0 ? '+' : '';
        return prefix + this._fmtCurrency(delta);
    }

    get dueDateClass() {
        return `phb-ribbon-meta-value${this.behindSchedule ? ' phb-ribbon-meta-value--alert' : ''}`;
    }

    // Tooltip value classes
    get tooltipEndDateClass() { return this.behindSchedule ? 'phb-tooltip-value phb-tooltip-value--alert' : 'phb-tooltip-value'; }
    get tooltipDeltaClass()   { return this.overBudget     ? 'phb-tooltip-value phb-tooltip-value--alert' : 'phb-tooltip-value phb-tooltip-value--ok'; }
    get tooltipScopeClass()   { return this.scopeExceeded  ? 'phb-tooltip-value phb-tooltip-value--alert' : 'phb-tooltip-value'; }

    get rootClass()    { return `phb-root${this.expanded ? ' phb-expanded' : ''}`; }
    get chevronLabel() { return this.expanded ? 'Collapse' : 'Expand'; }

    get arcDashArray()  { return `${ARC_CIRCUMFERENCE} ${ARC_CIRCUMFERENCE}`; }
    get arcDashOffset() {
        const pct = Math.min(Math.max(this.percentComplete, 0), 100);
        return ARC_CIRCUMFERENCE - (pct / 100) * ARC_CIRCUMFERENCE;
    }

    get ribbonBarStyle() {
        const pct = Math.min(Math.max(this.percentComplete, 0), 100);
        return `width:${pct}%`;
    }

    get priorityBadgeClass() {
        return `phb-priority-badge phb-priority-badge--${(this.priority).toLowerCase()}`;
    }
    get priorityIcon() {
        const p = this.priority.toLowerCase();
        if (p === 'high') return '▲';
        if (p === 'medium') return '◆';
        return '▼';
    }

    get scheduleCardClass() { return `phb-ind-card ${this.behindSchedule ? 'phb-ind-card--alert' : 'phb-ind-card--ok'}`; }
    get budgetCardClass()   { return `phb-ind-card ${this.overBudget    ? 'phb-ind-card--alert' : 'phb-ind-card--ok'}`; }
    get scopeCardClass()    { return `phb-ind-card ${this.scopeExceeded ? 'phb-ind-card--alert' : 'phb-ind-card--ok'}`; }

    get schedulePillClass() { return `phb-pill ${this.behindSchedule ? 'phb-pill--alert' : 'phb-pill--ok'}`; }
    get budgetPillClass()   { return `phb-pill ${this.overBudget    ? 'phb-pill--alert' : 'phb-pill--ok'}`; }
    get scopePillClass()    { return `phb-pill ${this.scopeExceeded ? 'phb-pill--alert' : 'phb-pill--ok'}`; }

    get scheduleLabel() { return this.behindSchedule ? 'Behind Schedule' : 'On Track'; }
    get budgetLabel()   { return this.overBudget     ? 'Over Budget'     : 'Within Budget'; }
    get scopeLabel()    { return this.scopeExceeded  ? 'Scope Exceeded'  : 'In Scope'; }
}
