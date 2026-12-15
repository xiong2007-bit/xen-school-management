import { useEffect, useState, type FormEvent } from "react";
import { Plus, Search, RefreshCw, UserRound, Users, BriefcaseBusiness, X } from "lucide-react";
import { supabase } from "../../lib/supabase";

type Section = "students" | "guardians" | "staff";
type PersonRow = Record<string, any>;
const today = () => new Date().toISOString().slice(0, 10);

export default function PeopleManagement({ schoolId, schoolCode, section }: { schoolId: string; schoolCode: string; section: Section }) {
  const [rows,setRows]=useState<PersonRow[]>([]);
  const [students,setStudents]=useState<PersonRow[]>([]);
  const [loading,setLoading]=useState(true);
  const [saving,setSaving]=useState(false);
  const [query,setQuery]=useState("");
  const [error,setError]=useState("");
  const [message,setMessage]=useState("");
  const [showForm,setShowForm]=useState(false);
  const [form,setForm]=useState<Record<string,string>>({});
  const config = {
    students:{title:"Student directory",subtitle:"Register learners and maintain their school records.",icon:Users,button:"Register student"},
    guardians:{title:"Guardian directory",subtitle:"Register guardians and link them to learners.",icon:UserRound,button:"Add guardian"},
    staff:{title:"Staff directory",subtitle:"Maintain staff profiles and employment details.",icon:BriefcaseBusiness,button:"Add staff member"}
  }[section];
  async function load(){
    if(!supabase||!schoolId)return;
    setLoading(true);setError("");
    try{
      if(section==="students"){
        const {data,error}=await supabase.from("students").select("id,student_number,legal_first_name,legal_last_name,preferred_name,date_of_birth,sex,status,admission_date").eq("school_id",schoolId).order("legal_last_name").limit(500);
        if(error)throw error;setRows(data||[]);
      } else if(section==="guardians"){
        const [{data,error},{data:studentRows,error:studentError}]=await Promise.all([
          supabase.from("guardians").select("id,first_name,last_name,email,phone,preferred_contact_method").eq("school_id",schoolId).order("last_name").limit(500),
          supabase.from("students").select("id,student_number,legal_first_name,legal_last_name").eq("school_id",schoolId).order("legal_last_name").limit(500)
        ]);
        if(error)throw error;if(studentError)throw studentError;setRows(data||[]);setStudents(studentRows||[]);
      } else {
        const {data,error}=await supabase.from("staff").select("id,staff_number,first_name,last_name,email,phone,status").eq("school_id",schoolId).order("last_name").limit(500);
        if(error)throw error;setRows(data||[]);
      }
    }catch(e:any){setError(e.message||"Could not load records.");}
    finally{setLoading(false);}
  }
  useEffect(()=>{void load();},[schoolId,section]);
  const filtered=rows.filter(r=>Object.values(r).some(v=>String(v??"").toLowerCase().includes(query.toLowerCase())));
  function update(key:string,value:string){setForm(old=>({...old,[key]:value}));}
  async function submit(e:FormEvent){
    e.preventDefault();if(!supabase)return;setSaving(true);setError("");setMessage("");
    try{
      if(section==="students"){
        const {data:createdStudent,error}=await supabase.from("students").insert({school_id:schoolId,legal_first_name:form.first.trim(),legal_last_name:form.last.trim(),preferred_name:form.preferred.trim()||null,date_of_birth:form.dob||null,sex:form.sex||null,status:"enrolled",admission_date:form.admission||today()}).select("student_number").single();
        if(error)throw error;
        setMessage("Student registered. Generated student number: "+createdStudent.student_number);
      }else if(section==="guardians"){
        const {data:guardian,error}=await supabase.from("guardians").insert({school_id:schoolId,first_name:form.first.trim(),last_name:form.last.trim(),email:form.email.trim()||null,phone:form.phone.trim()||null,preferred_contact_method:form.contact||null}).select("id").single();
        if(error)throw error;
        if(form.student){
          const {error:linkError}=await supabase.from("guardian_student_links").insert({school_id:schoolId,guardian_id:guardian.id,student_id:form.student,relationship:form.relationship||"parent",verification_status:"pending",can_view_academic:false,can_view_attendance:false,can_view_finance:false,can_receive_messages:false,can_pick_up:false,valid_from:today()});
          if(linkError)throw new Error("Guardian saved, but the learner link failed: "+linkError.message);
        }
      }else{
        const {data:staff,error}=await supabase.from("staff").insert({school_id:schoolId,staff_number:form.number.trim(),first_name:form.first.trim(),last_name:form.last.trim(),email:form.email.trim()||null,phone:form.phone.trim()||null,status:"active"}).select("id").single();
        if(error)throw error;
        if(form.jobTitle){
          const {error:employmentError}=await supabase.from("staff_employment").insert({school_id:schoolId,staff_id:staff.id,job_title:form.jobTitle.trim(),start_date:form.start||today(),employment_type:form.type||"permanent"});
          if(employmentError)throw new Error("Staff profile saved, but employment details failed: "+employmentError.message);
        }
      }
      setShowForm(false);setForm({});if(section!=="students")setMessage("Record saved successfully.");await load();
    }catch(e:any){setError(e.message||"The record could not be saved. Check your role permissions.");}
    finally{setSaving(false);}
  }
  async function changeStudentStatus(id:string,status:string){
    if(!supabase)return;setError("");const {error}=await supabase.from("students").update({status}).eq("id",id).eq("school_id",schoolId);
    if(error)setError(error.message);else await load();
  }
  const Icon=config.icon;
  return <section className="panel full-panel">
    <div className="panel-head"><div><h3>{config.title}</h3><p>{config.subtitle} {rows.length} records.</p></div><div className="people-actions"><div className="searchbox"><Search size={16}/><input placeholder="Search records" value={query} onChange={e=>setQuery(e.target.value)}/>{query&&<button onClick={()=>setQuery("")}><X size={14}/></button>}</div><button className="btn-primary" onClick={()=>{setForm({});setShowForm(v=>!v);}}><Plus size={15}/>{config.button}</button><button className="btn-secondary" onClick={()=>void load()}><RefreshCw size={14}/></button></div></div>
    {message&&<div className="auth-success">{message}</div>}{error&&<div className="notice error"><div>{error}</div></div>}
    {showForm&&<form className="people-form" onSubmit={submit}>
      <label>First name<input required value={form.first||""} onChange={e=>update("first",e.target.value)}/></label>
      <label>Last name<input required value={form.last||""} onChange={e=>update("last",e.target.value)}/></label>
      {section==="students"&&<><div className="generated-id-field"><span>School ID</span><strong>{schoolCode||"Loading…"}</strong><small>Assigned automatically by XEN</small></div><div className="generated-id-field"><span>Student number</span><strong>{schoolCode?schoolCode+"-STU-######":"Generated on save"}</strong><small>Unique sequential number generated by the database</small></div><label>Preferred name<input value={form.preferred||""} onChange={e=>update("preferred",e.target.value)}/></label><label>Date of birth<input type="date" value={form.dob||""} onChange={e=>update("dob",e.target.value)}/></label><label>Sex<select value={form.sex||""} onChange={e=>update("sex",e.target.value)}><option value="">Not specified</option><option value="female">Female</option><option value="male">Male</option><option value="other">Other</option></select></label><label>Admission date<input type="date" value={form.admission||today()} onChange={e=>update("admission",e.target.value)}/></label></>}
      {section!=="students"&&<><label>Email<input type="email" value={form.email||""} onChange={e=>update("email",e.target.value)}/></label><label>Phone<input value={form.phone||""} onChange={e=>update("phone",e.target.value)}/></label></>}
      {section==="guardians"&&<><label>Relationship<select value={form.relationship||"parent"} onChange={e=>update("relationship",e.target.value)}><option value="parent">Parent</option><option value="guardian">Guardian</option><option value="grandparent">Grandparent</option><option value="sibling">Sibling</option><option value="other">Other</option></select></label><label>Link to learner (optional)<select value={form.student||""} onChange={e=>update("student",e.target.value)}><option value="">No learner selected</option>{students.map(s=><option key={s.id} value={s.id}>{s.student_number} — {s.legal_first_name} {s.legal_last_name}</option>)}</select></label><label>Preferred contact<select value={form.contact||""} onChange={e=>update("contact",e.target.value)}><option value="">Not set</option><option value="phone">Phone</option><option value="email">Email</option><option value="sms">SMS</option></select></label></>}
      {section==="staff"&&<><label>Staff number<input required value={form.number||""} onChange={e=>update("number",e.target.value)}/></label><label>Job title<input value={form.jobTitle||""} onChange={e=>update("jobTitle",e.target.value)} placeholder="e.g. Mathematics Teacher"/></label><label>Employment start<input type="date" value={form.start||today()} onChange={e=>update("start",e.target.value)}/></label><label>Employment type<select value={form.type||"permanent"} onChange={e=>update("type",e.target.value)}><option value="permanent">Permanent</option><option value="contract">Contract</option><option value="temporary">Temporary</option><option value="part_time">Part time</option></select></label></>}
      <div className="people-form-actions"><button className="btn-secondary" type="button" onClick={()=>setShowForm(false)}>Cancel</button><button className="btn-primary" type="submit" disabled={saving}>{saving?"Saving…":"Save record"}</button></div>
    </form>}
    {loading?<div className="empty-state">Loading records…</div>:filtered.length===0?<div className="empty-state"><div className="empty-icon"><Icon size={20}/></div><p>No records found. Add a record using the button above. Your account must have the appropriate school permission.</p></div>:<div className="table-wrap"><table><thead><tr>{(section==="students"?["Student","Number","Date of birth","Status","Admission"]:section==="guardians"?["Guardian","Email","Phone","Contact"]:["Staff member","Staff number","Email","Phone","Status"]).map(x=><th key={x}>{x.toUpperCase()}</th>)}</tr></thead><tbody>{filtered.map(r=><tr key={r.id}>{section==="students"?<><td>{r.legal_first_name} {r.legal_last_name}{r.preferred_name?" ("+r.preferred_name+")":""}</td><td className="mono">{r.student_number}</td><td>{r.date_of_birth||"—"}</td><td><select className="inline-status" value={r.status} onChange={e=>void changeStudentStatus(r.id,e.target.value)}><option value="applicant">Applicant</option><option value="enrolled">Enrolled</option><option value="withdrawn">Withdrawn</option><option value="graduated">Graduated</option><option value="archived">Archived</option></select></td><td>{r.admission_date||"—"}</td></>:section==="guardians"?<><td>{r.first_name} {r.last_name}</td><td>{r.email||"—"}</td><td>{r.phone||"—"}</td><td>{r.preferred_contact_method||"—"}</td></>:<><td>{r.first_name} {r.last_name}</td><td className="mono">{r.staff_number}</td><td>{r.email||"—"}</td><td>{r.phone||"—"}</td><td><span className={"badge "+r.status}>{r.status}</span></td></>}</tr>)}</tbody></table></div>}
  </section>;
}
