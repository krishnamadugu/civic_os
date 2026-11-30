part of 'main.dart';

// District portal directory: https://andhrapradesh.s3waas.gov.in/
// Markapuram and Polavaram use their new district portals.
const _districts = {
  'allurisitharamaraju': 'Alluri Sitharama Raju',
  'anakapalli': 'Anakapalli',
  'ananthapuramu': 'Ananthapuramu',
  'annamayya': 'Annamayya',
  'bapatla': 'Bapatla',
  'konaseema': 'Dr. B.R. Ambedkar Konaseema',
  'chittoor': 'Chittoor',
  'eastgodavari': 'East Godavari',
  'eluru': 'Eluru',
  'guntur': 'Guntur',
  'kakinada': 'Kakinada',
  'krishna': 'Krishna',
  'kurnool': 'Kurnool',
  'markapuram': 'Markapuram',
  'nandyal': 'Nandyal',
  'ntr': 'NTR',
  'palnadu': 'Palnadu',
  'parvathipurammanyam': 'Parvathipuram Manyam',
  'polavaram': 'Polavaram',
  'prakasam': 'Prakasam',
  'srisathyasai': 'Sri Sathya Sai',
  'spsnellore': 'SPSR Nellore',
  'srikakulam': 'Srikakulam',
  'tirupati': 'Tirupati',
  'visakhapatnam': 'Visakhapatnam',
  'vizianagaram': 'Vizianagaram',
  'westgodavari': 'West Godavari',
  'kadapa': 'YSR Kadapa',
};

String _districtPortal(String district) => 'https://$district.ap.gov.in/';
const _municipal = 'https://cdma.ap.gov.in/services/online-services/';
const _registration = 'https://registration.ap.gov.in/';
const _permits = 'https://portal.apdpms.ap.gov.in/';
const _rera = 'https://rera.ap.gov.in/';

enum _Journey {
  build('Buy land / self-construction'),
  flat('Buy a flat'),
  house('Buy a completed house');

  const _Journey(this.title);
  final String title;

  List<_Stage> get stages => switch (this) {
    build => [
      _landVisit,
      _title,
      _finance,
      _register,
      _vlt,
      _municipalWork,
      _plan,
      _building,
      _occupancy,
    ],
    flat => [
      _flatVisit,
      _project,
      _title,
      _finance,
      _register,
      _flatHandover,
      _tax,
    ],
    house => [
      _houseVisit,
      _title,
      _houseApprovals,
      _finance,
      _register,
      _tax,
      _houseHandover,
    ],
  };
}

class _Stage {
  const _Stage(this.id, this.title, this.detail, this.documents, {this.portal});
  final String id;
  final String title;
  final String detail;
  final List<String> documents;
  final (String, String)? portal;
}

const _landVisit = _Stage(
  'land-visit',
  'Land visit',
  'Compare the site with its recorded survey number, boundaries and access. Ask the local authority to confirm land use and layout status before committing to the purchase.',
  [
    'Survey sketch or plot plan',
    'Layout approval reference',
    'Boundary and access notes',
  ],
);
const _flatVisit = _Stage(
  'flat-visit',
  'Visit the flat or project',
  'Confirm the unit, floor, area, parking and common areas. Ask the seller or promoter to itemize the price and handover terms.',
  [
    'Unit floor plan',
    'Itemized price sheet',
    'Parking and common-area details',
  ],
);
const _houseVisit = _Stage(
  'house-visit',
  'Visit the completed house',
  'Compare the address and boundaries against property records. Ask a qualified professional to inspect the building condition before committing.',
  ['Property plan', 'Inspection notes', 'Utility and maintenance records'],
);
const _title = _Stage(
  'title',
  'Sale deed and title checks',
  'Have a qualified local reviewer check ownership, the chain of prior deeds, encumbrances, seller authority and the draft sale deed. Ask the registrar which records and search period apply.',
  [
    'Encumbrance certificate (EC)',
    'Link documents / prior deeds',
    'Seller authority records',
    'Draft sale deed',
  ],
  portal: ('AP Registration and Stamps', _registration),
);
const _finance = _Stage(
  'finance',
  'Bank loan or proof of funds',
  'Agree financing and disbursement milestones with the lender before fixing a registration date. A construction loan can also need a sanctioned plan and progress evidence later.',
  [
    'Loan sanction or proof of funds',
    'Lender valuation and legal checklist',
    'Disbursement schedule',
  ],
);
const _register = _Stage(
  'register',
  'Sale deed registration',
  'Confirm the Sub-Registrar Office, appointment, applicable fees and signing requirements. Retain the registered deed and receipt after execution.',
  [
    'Final sale deed',
    'Appointment confirmation',
    'Registered deed and receipt',
  ],
  portal: ('AP Registration and Stamps', _registration),
);
const _vlt = _Stage(
  'vlt',
  'Vacant Land Tax (VLT)',
  'Check whether the local body assesses the plot for vacant land tax. Ask about assessment, dues and how the account should be updated after purchase.',
  [
    'VLT assessment or account reference',
    'Latest dues or payment record',
    'Registered sale deed',
  ],
  portal: ('CDMA municipal and VLT services', _municipal),
);
const _municipalWork = _Stage(
  'municipal',
  'Municipal and land-record work',
  'Confirm which office handles the ownership update and whether layout, land-use or local clearances are needed. Keep acknowledgements from the relevant authorities.',
  [
    'Ownership update acknowledgement',
    'Land-use or layout confirmation',
    'Applicable local clearances',
  ],
  portal: ('CDMA municipal services', _municipal),
);
const _plan = _Stage(
  'plan',
  'Engineer drawings and plan approval',
  'Engage an appropriately registered professional to prepare drawings. Confirm the authority and applicable requirements before submitting through the official permit route.',
  [
    'Site survey',
    'Engineer drawings and estimates',
    'Professional registration details',
    'Sanctioned plan or permit',
  ],
  portal: ('APDPMS building permissions', _permits),
);
const _building = _Stage(
  'building',
  'Construction and inspections',
  'Track the sanctioned drawings, inspection milestones and any changes that need clearance. Coordinate staged disbursements with the lender where relevant.',
  ['Approved drawings', 'Inspection records', 'Lender stage certificates'],
);
const _occupancy = _Stage(
  'occupancy',
  'Completion and occupancy',
  'Ask the issuing authority which completion or occupancy records apply. Confirm any final inspections, tax assessment updates and utility formalities.',
  [
    'Completion records',
    'Occupancy certificate where applicable',
    'Tax and utility records',
  ],
  portal: ('APDPMS building permissions', _permits),
);
const _project = _Stage(
  'project',
  'Project, promoter and approvals',
  'Check AP RERA registration where applicable, verify project disclosures and compare the offered unit with the sanctioned plans. Confirm occupancy status for a finished flat.',
  [
    'AP RERA project record where applicable',
    'Sanctioned plan',
    'Agreement for sale',
    'Occupancy certificate where applicable',
  ],
  portal: ('Andhra Pradesh RERA', _rera),
);
const _flatHandover = _Stage(
  'flat-handover',
  'Possession and association handover',
  'Check the possession date, snag list, meter readings, keys and association charges. Keep copies of the builder or seller handover records.',
  [
    'Possession letter',
    'Snag and handover checklist',
    'Association dues statement',
  ],
);
const _houseApprovals = _Stage(
  'house-approvals',
  'Existing approvals and dues',
  'Compare the existing building with the approved plans. Check tax and utility dues and confirm which completion or occupancy records apply.',
  [
    'Sanctioned building plan',
    'Property tax assessment and dues',
    'Occupancy certificate where applicable',
    'Utility dues statements',
  ],
  portal: ('APDPMS building permissions', _permits),
);
const _tax = _Stage(
  'tax',
  'Tax, ownership and utility updates',
  'Ask the local body how to update the property-tax account and ownership details. Arrange any utility or association account transfers relevant to the property.',
  [
    'Registered sale deed',
    'Property-tax assessment',
    'Transfer acknowledgements',
  ],
  portal: ('CDMA municipal services', _municipal),
);
const _houseHandover = _Stage(
  'house-handover',
  'Possession and keys',
  'Confirm the handover date, keys, inventory, meter readings and any agreed repairs. Keep written acknowledgements and applicable warranties.',
  [
    'Possession acknowledgement',
    'Inventory and meter readings',
    'Warranties and service records',
  ],
);
