// To generate prolog facts:
// >npm install moment-timezone
// >npm install fs
// >node timezones.js > timezones.db
// Replace tz/tzRef/tz_Offsets facts in timezones.pro with facts from timezones.db
// Redefine if necessary gmtTZid : integer = 390. in timezones.cl
// Look for: replace +010000... with 9999-12-31 23:59:59

var moment = require('moment-timezone');
var fs = require("fs");

// tz facts
// map: {normalizedZoneName->ZoneNameNumber}
const map = new Map();
// Collect TZ names
var zones=moment.tz.names();
// Collect TZ links
var links=moment.tz._links;
var idx=1;
for (const zoneName of zones) 
{
  var normalizedZoneName = zoneName.toLowerCase().replaceAll("/","_");

  map.set(normalizedZoneName, idx);

  console.log("tz("+idx+",\""+zoneName+"\").")
  idx++;
}

// tzRef facts

// Collect TZ names
var zones=moment.tz.names();
// Collect TZ links
var links=moment.tz._links;
var idx=1;
var normalizedLink = {};
for (const property in links) 
{
  // the links has (TZ1->TZ2) and (TZ2->TZ1)
  // normalizedLink excludes (TZ2->TZ1) if (TZ1->TZ2) exists
  var ref = normalizedLink[links[property]];
  if( ref !== property )
  {
    normalizedLink[property]=links[property];
  }
}

for (const zoneName of zones) 
{
  var normalizedZoneName = zoneName.toLowerCase().replaceAll("/","_");

  var ref = normalizedLink[normalizedZoneName];
  if (ref !== undefined)
  {
    console.log("tzRef("+map.get(normalizedZoneName)+","+map.get(ref)+").");
  }
}

// missing ref: Etc/GMT->Zulu (=Greenwich)
console.log("tzRef(497,596)."); 

// tzOffest for all zones !!!!!!

var zones=moment.tz.names()
// Constants
const beginDate = "0001-01-01T00:00:00.000Z";
const endDate = "9999-12-31T23:59:59.000Z";
for (const zoneName of zones) 
{
  var z=moment.tz.zone(zoneName);
  var ref = normalizedLink[zoneName.toLowerCase().replaceAll("/","_")];
  if(ref !== undefined)
  {
    continue;
  }

  // Definitions
  var offsets = z.offsets
  var untils = z.untils
  var skip = false;
  var len = untils.length;
  for (let idx =0; idx < len; idx++)
  {
    var s = moment.tz(untils[idx], z.name).format();
    var d = new Date(Date.parse(s));
    var y = d.getYear();
    // 2030 year included
    if (y > 130 || skip === true)
    {
      skip = true;
      continue;
    }
     var iso = undefined;
     try
     {
       iso = d.toISOString();
     }
     catch
     {
       if (idx>0)
       {
         var s2 = moment.tz(untils[idx-1], z.name).format();
         var d2 = new Date(Date.parse(s2));
         iso = d2.toISOString();
       }
       else
       {
         iso = endDate;
        }
     }
     if (idx===0)
     {
       var offset = -Math.round(offsets[idx]);
       var d3 = new Date(Date.parse(iso));
       var isoLocal = moment(d3).add(offset, 'm').toDate();
       console.log("tz_Offsets("+map.get(z.name.toLowerCase().replaceAll("/","_"))+",\""+
         beginDate.replaceAll("T", " ").replaceAll(".000Z","")+"\",\""+
         iso.replaceAll("T", " ").replaceAll(".000Z","")+"\",\""+
         beginDate.replaceAll("T", " ").replaceAll(".000Z","")+"\",\""+
         isoLocal.toISOString().replaceAll("T", " ").replaceAll(".000Z","")+"\","+offset+").",);
     }
     else if (idx===len-1)
     {
       var offset = -Math.round(offsets[idx]);
       var d3 = new Date(Date.parse(iso));
       var isoLocal = moment(d3).add(offset, 'm').toDate();
       console.log("tz_Offsets("+map.get(z.name.toLowerCase().replaceAll("/","_"))+",\""+iso.replaceAll("T", " ").replaceAll(".000Z","")+"\",\""+ 
         endDate.replaceAll("T", " ").replaceAll(".000Z","")+"\",\""+ 
         isoLocal.toISOString().replaceAll("T", " ").replaceAll(".000Z","")+"\",\""+ 
         endDate.replaceAll("T", " ").replaceAll(".000Z","")+"\","+offset+").",);
     }
     else
     {
       var offset = -Math.round(offsets[idx]);
       var s1 = moment.tz(untils[idx-1], z.name).format();
       var d1 = new Date(Date.parse(s1));
       var d1Local = moment(d1).add(offset, 'm').toDate();
       var d3 = new Date(Date.parse(iso));
       var isoLocal = moment(d3).add(offset, 'm').toDate();
      
       console.log("tz_Offsets("+map.get(z.name.toLowerCase().replaceAll("/","_"))+",\""+
         d1.toISOString().replaceAll("T", " ").replaceAll(".000Z","")+"\",\""+ 
         iso.replaceAll("T", " ").replaceAll(".000Z","")+"\",\""+
         d1Local.toISOString().replaceAll("T", " ").replaceAll(".000Z","")+"\",\""+
         isoLocal.toISOString().replaceAll("T", " ").replaceAll(".000Z","")+"\","+offset+").",);
     }
  }
}

// map_IannaTZ_MSTZ facts
var IanaWindowsTzMap = fs.readFileSync("IANAWindowsTzMap.db").toString();
console.log(IanaWindowsTzMap);
