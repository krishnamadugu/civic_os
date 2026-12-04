part of 'main.dart';

// District portal directory: https://andhrapradesh.s3waas.gov.in/
// Markapuram and Polavaram use their new district portals.
const _andhraDistricts = {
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

// https://www.telangana.gov.in/about/districts/
const _telanganaDistricts = {
  'adilabad': 'Adilabad',
  'kothagudem': 'Bhadradri Kothagudem',
  'hanumakonda': 'Hanumakonda',
  'hyderabad': 'Hyderabad',
  'jagtial': 'Jagtial',
  'jangaon': 'Jangaon',
  'bhoopalapally': 'Jayashankar Bhupalpally',
  'gadwal': 'Jogulamba Gadwal',
  'kamareddy': 'Kamareddy',
  'karimnagar': 'Karimnagar',
  'khammam': 'Khammam',
  'asifabad': 'Kumuram Bheem',
  'mahabubabad': 'Mahabubabad',
  'mahabubnagar': 'Mahabubnagar',
  'mancherial': 'Mancherial',
  'medak': 'Medak',
  'medchal-malkajgiri': 'Medchal-Malkajgiri',
  'mulugu': 'Mulugu',
  'nagarkurnool': 'Nagarkurnool',
  'nalgonda': 'Nalgonda',
  'narayanpet': 'Narayanpet',
  'nirmal': 'Nirmal',
  'nizamabad': 'Nizamabad',
  'peddapalli': 'Peddapalli',
  'rajannasircilla': 'Rajanna Sircilla',
  'rangareddy': 'Rangareddy',
  'sangareddy': 'Sangareddy',
  'siddipet': 'Siddipet',
  'suryapet': 'Suryapet',
  'vikarabad': 'Vikarabad',
  'wanaparthy': 'Wanaparthy',
  'warangal': 'Warangal',
  'yadadri': 'Yadadri Bhuvanagiri',
};

enum _Region {
  andhra('Andhra Pradesh', 'guntur', 'ap.gov.in', _andhraDistricts),
  telangana('Telangana', 'hyderabad', 'telangana.gov.in', _telanganaDistricts);

  const _Region(this.title, this.defaultDistrict, this.domain, this.districts);
  final String title;
  final String defaultDistrict;
  final String domain;
  final Map<String, String> districts;

  String districtPortal(String district) => 'https://$district.$domain/';
}

const _tgLand = (
  'Bhu Bharati land records',
  'https://bhubharati.telangana.gov.in/homePage?lang=en',
);
const _tgRegistration = (
  'Telangana registration services',
  'https://bhubharati.telangana.gov.in/information',
);
const _tgMunicipal = (
  'Telangana eMunicipal',
  'https://emunicipal.telangana.gov.in/',
);
const _tgPermit = (
  'Telangana BuildNow checklist',
  'https://buildnow.telangana.gov.in/checklist/',
);
const _tgRera = ('Telangana RERA', 'https://rera.telangana.gov.in/');

const _municipal = 'https://cdma.ap.gov.in/services/online-services/';
const _registration = 'https://registration.ap.gov.in/';
const _permits = 'https://portal.apdpms.ap.gov.in/';
const _rera = 'https://rera.ap.gov.in/';

enum _Journey {
  build('Buy land / self-construction'),
  flat('Buy a flat'),
  house('Buy a completed house'),
  owned('Paperwork for an existing property');

  const _Journey(this.title);
  final String title;

  List<_Stage> get stages => switch (this) {
    owned => [_ownedRecords, _municipalWork, _plan, _occupancy],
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

const _ownedRecords = _Stage(
  'owned-records',
  'Gather existing property records',
  'Identify the paperwork or approval you need. Compare the records for the property and ask the captain to help identify missing documents.',
  [
    'Existing deed or ownership record',
    'Property tax or VLT record',
    'Existing plan or approval where applicable',
  ],
);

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

List<_Stage> _stagesFor(_Region region, _Journey journey) {
  if (region == _Region.andhra) return journey.stages;
  return [
    for (final stage in journey.stages)
      switch (stage.id) {
        'title' => _Stage(
          stage.id,
          stage.title,
          'Check the EC, prior deeds and seller authority with a qualified reviewer. Ask which Registration and Stamps services apply and whether Bhu Bharati records are relevant to the parcel.',
          stage.documents,
          portal: _tgRegistration,
        ),
        'register' => _Stage(
          stage.id,
          stage.title,
          'Confirm the Telangana registration route for the property category. Check the responsible office, appointment and how to obtain the registered deed.',
          stage.documents,
          portal: _tgRegistration,
        ),
        'vlt' => const _Stage(
          'land-records',
          'Telangana land records and ownership update',
          'Ask the revenue office whether Bhu Bharati applies to the parcel and whether a mutation or record correction is needed.',
          [
            'Registered sale deed',
            'Applicable revenue record',
            'Mutation acknowledgement',
          ],
          portal: _tgLand,
        ),
        'municipal' || 'tax' => _Stage(
          stage.id,
          stage.title,
          'Confirm the local body and whether an ownership, property-tax or vacant-land-tax account needs updating. In the Hyderabad area, verify whether GHMC handles the parcel.',
          stage.documents,
          portal: _tgMunicipal,
        ),
        'plan' => const _Stage(
          'plan',
          'Engineer drawings and BuildNow approvals',
          'Ask the planning authority and a qualified professional which BuildNow application category and drawings apply. Check the category-specific documents before submitting.',
          [
            'Ownership and link documents',
            'Site photographs',
            'Layout or plan approvals where applicable',
            'Drawings or undertaking where required',
          ],
          portal: _tgPermit,
        ),
        'occupancy' || 'house-approvals' => _Stage(
          stage.id,
          stage.title,
          stage.detail,
          stage.documents,
          portal: _tgPermit,
        ),
        'project' => const _Stage(
          'project',
          'Telangana RERA, promoter and approvals',
          'Check the project and promoter on Telangana RERA where applicable. Compare the unit with approved plans and ask for occupancy records for a finished flat.',
          [
            'Telangana RERA project record where applicable',
            'Sanctioned plan',
            'Agreement for sale',
            'Occupancy certificate where applicable',
          ],
          portal: _tgRera,
        ),
        _ => stage,
      },
  ];
}

const _journeyDocumentHelp = {
  'Existing deed or ownership record':
      'Start here to identify the property and the recorded owner.',
  'Property tax or VLT record':
      'Find the local account and any amounts to check. VLT means Vacant Land Tax.',
  'Existing plan or approval where applicable':
      'Shows what was previously approved and gives the issuing office a reference.',
  'Survey sketch or plot plan':
      'Shows the parcel outline so you can compare the recorded boundaries with the site.',
  'Layout approval reference':
      'Use the reference to look up the approved subdivision and compare the plot number.',
  'Boundary and access notes':
      'Record what you saw on the visit, including entrances, adjoining plots and any unclear boundaries.',
  'Unit floor plan':
      'Check which rooms, dimensions and areas belong to the flat you are considering.',
  'Itemized price sheet':
      'Separates the base price from parking, maintenance and other charges so you can compare the total.',
  'Parking and common-area details':
      'Clarifies the space you can use privately and what you share with other residents.',
  'Property plan':
      'Use it to compare the layout and boundaries with the house you visited.',
  'Inspection notes':
      'Keep the professional’s observations and questions about repairs or follow-up.',
  'Utility and maintenance records':
      'Show service connections and recurring bills to review before handover.',
  'Encumbrance certificate (EC)':
      'Summarizes registered entries found for the property during a search period. Ask a qualified reviewer to interpret the entries and any gaps.',
  'Link documents / prior deeds':
      'Earlier deeds help a reviewer trace how the property passed between owners.',
  'Seller authority records':
      'Help a reviewer establish who has authority to act or sign for the seller.',
  'Draft sale deed':
      'The proposed transfer document. Review the property description, parties and terms before signing.',
  'Loan sanction or proof of funds':
      'Shows the lender’s approved amount and conditions, or the funds you plan to use.',
  'Lender valuation and legal checklist':
      'Shows what the lender is assessing and what information it still needs.',
  'Disbursement schedule':
      'Explains when the lender expects to release each part of the loan.',
  'Final sale deed':
      'The version prepared for signing. Compare it with the draft already reviewed.',
  'Appointment confirmation':
      'Keep the office, date, time and booking reference together.',
  'Registered deed and receipt':
      'Keep the registered copy and receipt so you can find the transaction later.',
  'VLT assessment or account reference':
      'Identifies the vacant land tax account for the plot.',
  'Latest dues or payment record':
      'Shows charges or payments to reconcile with the local account.',
  'Registered sale deed':
      'Use the registered deed reference when asking an office to update its records.',
  'Ownership update acknowledgement':
      'A reference for tracking a request to change the name in an existing office record.',
  'Land-use or layout confirmation':
      'Helps you check permitted use and which approved layout identifies the parcel.',
  'Applicable local clearances':
      'Keep any separate permissions the responsible authority identifies for your property.',
  'Site survey':
      'Measurements and boundaries that the professional uses as the basis for drawings.',
  'Engineer drawings and estimates':
      'Show the proposed work and expected quantities or cost.',
  'Professional registration details':
      'Help you check who prepared or signed the application drawings.',
  'Sanctioned plan or permit':
      'A sanctioned plan is a drawing approved by the authority. Keep the permit and approved version together.',
  'Approved drawings':
      'Use the approved version as a reference when reviewing changes on site.',
  'Inspection records':
      'Show what was inspected, when and which items needed follow-up.',
  'Lender stage certificates':
      'Document construction progress when a lender releases funds in stages.',
  'Completion records':
      'Record what was finished and help the issuing authority compare it with the approved work.',
  'Occupancy certificate where applicable':
      'Records the authority’s permission to occupy the building or the part covered by the certificate.',
  'Tax and utility records':
      'Identify the accounts to check once the work is finished.',
  'AP RERA project record where applicable':
      'RERA is the real estate regulator. Its project record helps you check the developer and published project details.',
  'Telangana RERA project record where applicable':
      'RERA is the real estate regulator. Its project record helps you check the developer and published project details.',
  'Sanctioned plan':
      'An authority-approved drawing you can compare with the unit or building offered to you.',
  'Agreement for sale':
      'Sets out the agreed price, payment schedule and handover terms for review before you commit.',
  'Possession letter':
      'Records when the builder or seller handed over the property.',
  'Snag and handover checklist':
      'A snag is an item needing repair or finishing. Track those items alongside keys and meter readings.',
  'Association dues statement':
      'Sets out charges from the residents’ association for the property.',
  'Sanctioned building plan':
      'Shows the approved building layout to compare with the house on site.',
  'Property tax assessment and dues':
      'Shows which property the local authority taxes and what is recorded as due.',
  'Utility dues statements':
      'Help you check balances on electricity, water or other service accounts.',
  'Property-tax assessment':
      'Shows how the local tax account describes and assesses the property.',
  'Transfer acknowledgements':
      'Give you reference numbers for following up on changes to an account or record.',
  'Possession acknowledgement':
      'A written record that the property and keys were handed over.',
  'Inventory and meter readings':
      'Record what came with the house and the readings at handover.',
  'Warranties and service records':
      'Help you identify what is covered, by whom and for how long.',
  'Applicable revenue record':
      'The relevant land record maintained by the revenue office for this parcel.',
  'Mutation acknowledgement':
      'Mutation means updating the name in a land or revenue record. Keep the acknowledgement to track that request.',
  'Ownership and link documents':
      'Current and earlier papers help identify the property and trace its recorded ownership.',
  'Site photographs':
      'Show the plot and surroundings as they appeared when the application was prepared.',
  'Layout or plan approvals where applicable':
      'Give the authority a reference for approvals already issued.',
  'Drawings or undertaking where required':
      'An undertaking is a signed statement or commitment. Ask which drawings or statements apply to your application.',
};
