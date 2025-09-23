//
//  VikratiResultVC.swift
//  SaNaay Wellness
//
//  Created by DEEPAK JAIN on 22/10/23.
//

import UIKit
import Alamofire
import WebKit

class VikratiResultVC: UIViewController, WKNavigationDelegate, WKUIDelegate, delegate_selection_Action {
    
    var str_pdf_name = ""
    var str_K_presentage_Cloud = ""
    var str_P_presentage_Cloud = ""
    var str_V_presentage_Cloud = ""
    
    var resultDic: [String: Any] = [String: Any]()

    var arr_section = [[String: Any]]()
    var dic_AllData = [String: Any]()
    var resultParams = [SparshnaResultParamModel]()
//  var currentKPVStatus = Utils.getYourCurrentKPVState()
    var Cloud_currentKPVStatus = Utils.getYourCurrentKPVState()
    
    @IBOutlet weak var tblView: UITableView!
    @IBOutlet weak var webView_iPad: WKWebView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.

        
        //Register Table Cell
        self.tblView.register(nibWithCellClass: CurrentBalTableCell.self)
        self.tblView.register(nibWithCellClass: ParamsTableCell.self)
        self.tblView.register(nibWithCellClass: MenualAssessmentTableCell.self)
        
        //self.configureUI()
        self.configureUI_forCloud_logic()
        self.setupParamsData()
        self.manageSection()
    }
    
//    func configureUI() {
//        var kaphaCount = 0.0
//        var pittaCount = 0.0
//        var vataCount = 0.0
//        self.currentKPVStatus = Utils.getYourCurrentKPVState()
//
//        if let str_vikriti = appDelegate.dic_patient_response?.vikriti_prensentage as? String {
//            var str_vikritiPrensentage = str_vikriti.replacingOccurrences(of: "[", with: "")
//            str_vikritiPrensentage = str_vikritiPrensentage.replacingOccurrences(of: "]", with: "")
//            str_vikritiPrensentage = str_vikritiPrensentage.replacingOccurrences(of: "\"", with: "")
//            let arrPrashnaScore:[String] = str_vikritiPrensentage.components(separatedBy: ",")
//            if  arrPrashnaScore.count == 3 {
//                kaphaCount += Double(arrPrashnaScore[0].trimed()) ?? 0
//                pittaCount += Double(arrPrashnaScore[1].trimed()) ?? 0
//                vataCount += Double(arrPrashnaScore[2].trimed()) ?? 0
//            } else {
//                return
//            }
//        } else {
//            return
//        }
//
//        let total = kaphaCount + pittaCount + vataCount
//
//        let percentKapha = round(kaphaCount*100.0/total)
//        let percentPitta =  round(pittaCount*100.0/total)
//        let percentVata =  round(vataCount*100.0/total)
//
//        self.str_K_presentage_V = "\(Int(percentKapha))%"
//        self.str_P_presentage_V = "\(Int(percentPitta))%"
//
//        if (Int(percentKapha) + Int(percentPitta) + Int(percentVata)) == 100 {
//            self.str_V_presentage_V = "\(Int(percentVata))%"
//        } else {
//            self.str_V_presentage_V = "\(Int(100 - (percentKapha + percentPitta)))%"
//        }
//    }
    
    func configureUI_forCloud_logic() {
        var kaphaCount = 0.0
        var pittaCount = 0.0
        var vataCount = 0.0
        self.Cloud_currentKPVStatus = Utils.getYourCurrentKPVState_Temp_Cloud()

        if let str_vikriti = appDelegate.dic_patient_response?.cloud_vikriti_prensentage as? String {
            var str_vikritiPrensentage = str_vikriti.replacingOccurrences(of: "[", with: "")
            str_vikritiPrensentage = str_vikritiPrensentage.replacingOccurrences(of: "]", with: "")
            str_vikritiPrensentage = str_vikritiPrensentage.replacingOccurrences(of: "\"", with: "")
            let arrPrashnaScore:[String] = str_vikritiPrensentage.components(separatedBy: ",")
            if  arrPrashnaScore.count == 3 {
                kaphaCount += Double(arrPrashnaScore[0].trimed()) ?? 0
                pittaCount += Double(arrPrashnaScore[1].trimed()) ?? 0
                vataCount += Double(arrPrashnaScore[2].trimed()) ?? 0
            } else {
                return
            }
        } else {
            return
        }

        let total = kaphaCount + pittaCount + vataCount

        let percentKapha = round(kaphaCount*100.0/total)
        let percentPitta =  round(pittaCount*100.0/total)
        let percentVata =  round(vataCount*100.0/total)

        self.str_K_presentage_Cloud = "\(Int(percentKapha))%"
        self.str_P_presentage_Cloud = "\(Int(percentPitta))%"

        if (Int(percentKapha) + Int(percentPitta) + Int(percentVata)) == 100 {
            self.str_V_presentage_Cloud = "\(Int(percentVata))%"
        } else {
            self.str_V_presentage_Cloud = "\(Int(100 - (percentKapha + percentPitta)))%"
        }
    }
    

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */
    
    //MARK: - UIButton Action
    @IBAction func btn_Back_Action(_ sender: UIButton) {
        //self.back_cklick()
    }
    
    func back_cklick() {
        var is_back = false
        if let stackVCs = self.navigationController?.viewControllers {
            if let activeSubVC = stackVCs.first(where: { type(of: $0) == HomeVC.self }) {
                is_back = true
                self.navigationController?.popToViewController(activeSubVC, animated: true)
            }
        }
        
        if is_back == false {
            self.navigationController?.popViewController(animated: true)
        }
    }

}

//MARK: - UITableView Delegate DataSource Method

extension VikratiResultVC: UITableViewDelegate, UITableViewDataSource {
    
    func getLastAssessmentData()  -> [String: Any]  {
        //kUserDefaults.value(forKey: LAST_ASSESSMENT_DATA) as? String
        guard let lastAssData = appDelegate.dic_patient_response?.last_assessment_data as? String, !lastAssData.isEmpty else {
            return [:]
        }
        let resultString = lastAssData
        guard let dataStr = resultString.data(using: .utf8) else {
            return [:]
        }
        
        do {
            let jsonData = try JSONSerialization.jsonObject(with: dataStr, options: .allowFragments)
            let resultDic = jsonData as! [String: Any]
            print(resultDic)
            return resultDic
        } catch let error {
            print(error)
            return [:]
        }
    }
    
    func setupParamsData() {
        self.dic_AllData["current_dosha"] = self.Cloud_currentKPVStatus.rawValue.capitalized
        
        resultDic = getLastAssessmentData()
        
        let dic1 = ["favorite_id": 1,
                    "what_does_means": "- You may often feel bloating and constipation\n- Make sure you don't eat raw foods and veggies, steam them a bit and a drop of ghee is a must to correct Vata imbalance",
                    "aggravation_type": self.Cloud_currentKPVStatus.rawValue,
                    "short_description": "How fast your pulse beats, measured as high / medium / low.",
                    "parameter": "bpm",
                    "title": "Heart Rate"] as [String : Any]

        let dic2 = ["title": "Matra",
                    "what_does_means": "- Add rock salt to your diet\n- Hydrate as much as you can",
                    "favorite_id": 3,
                    "aggravation_type": self.Cloud_currentKPVStatus.rawValue,
                    "parameter": "sp",
                    "short_description": "Subjective pressure felt on physician’s fingers when blood vessel is full. Classified as high/medium/low."] as [String : Any]

        let dic3 = ["what_does_means": "Eat smaller regular meals and keep a regular check on your blood pressure.",
                    "title": "Tanaav",
                    "favorite_id": 4,
                    "aggravation_type": self.Cloud_currentKPVStatus.rawValue,
                    "short_description": "Subjective pressure felt of physician’s fingers when blood vessel is empty. Classified as high/medium/low.",
                    "parameter": "dp"] as [String : Any]

        let dic4 = ["aggravation_type": self.Cloud_currentKPVStatus.rawValue,
                    "parameter": "bala",
                    "short_description": "Subjective pressure felt on physician’s finger. Classified as weak/moderate/strong.",
                    "what_does_means": "- Hydrate as much as you can\n- Do not self-medicate",
                    "favorite_id": 6,
                    "title": "Pulse Pressure"] as [String : Any]

        let dic5 = ["short_description": "Subjective hardness of radial artery felt by physician. Classified as soft or moderately hard or hard and brittle.",
                    "parameter": "kath",
                    "favorite_id": 5,
                    "aggravation_type": self.Cloud_currentKPVStatus.rawValue,
                    "what_does_means": "- Maintain your heart health\n- Regular workouts and nutrition is the key",
                    "title": "Stiffness Index"] as [String : Any]

        let dic6 = ["short_description": "Subjective feeling of how the pulse is moving. Classified as slow and shallow/smooth and moderate/fast and strong.",
                    "aggravation_type": self.Cloud_currentKPVStatus.rawValue,
                    "parameter": "gati",
                    "favorite_id": 7,
                    "title": "Pulse Morphology",
                    "what_does_means": "- Warm nourishing food and oil massages will help you feel better"] as [String : Any]
        
        let dic10 = ["short_description": "Measure of the amount of oxygen-carrying hemoglobin in the blood relative to the amount of hemoglobin not carrying oxygen.",
                    "aggravation_type": self.Cloud_currentKPVStatus.rawValue,
                    "parameter": "o2r",
                    "favorite_id": 7,
                    "title": "SpO₂",
                    "what_does_means": ""] as [String : Any]

        let dic7 = ["favorite_id": 2,
                    "parameter": "rhythm",
                    "title": "Rhythm",
                    "short_description": "Rhythm or stability of pulse",
                    "aggravation_type": self.Cloud_currentKPVStatus.rawValue,
                    "what_does_means": "- Your tala tends to go irregular\n- Right nutrition, proper sleep and exercise is the key"] as [String : Any]

        let dic8 = ["title": "Body Mass Index",
                    "favorite_id": 9,
                    "parameter": "bmi",
                    "what_does_means": "",
                    "aggravation_type": self.Cloud_currentKPVStatus.rawValue,
                    "short_description": "Measure of body fat based on height and weight (kgs/sqm) that applies to adult men and women."] as [String : Any]

        let dic9 = ["parameter": "bmr",
                    "favorite_id": 10,
                    "what_does_means": "",
                    "aggravation_type": self.Cloud_currentKPVStatus.rawValue,
                    "short_description": "Calories burnt by an individual’s body at rest.",
                    "title": "Basal Metabolic Rate"] as [String : Any]
        
        var dataArray = [[String: Any]]()
        dataArray.append(dic1)
        dataArray.append(dic2)
        dataArray.append(dic3)
        dataArray.append(dic4)
        dataArray.append(dic5)
        dataArray.append(dic6)
        dataArray.append(dic10)
        dataArray.append(dic7)
        dataArray.append(dic8)
        dataArray.append(dic9)

        var resultParamArr = [SparshnaResultParamModel]()
        dataArray.forEach { data in
            let paramData = SparshnaResultParamModel(fromDictionary: data)
            if paramData.paramType == .bmi {
                let value = self.resultDic[paramData.paramType.rawValue] as? Double ?? 0
                paramData.paramStringValue = String(value)
            } else if paramData.paramType == .gati {
                let value = self.resultDic[paramData.paramType.rawValue] as? String ?? ""
                paramData.paramStringValue = value
            } else if paramData.paramType == .rythm {
                let value = self.resultDic["rythm"] as? Int ?? 0
                paramData.paramStringValue = String(value)
            } else {
                let value = self.resultDic[paramData.paramType.rawValue] as? Int ?? 0
                paramData.paramStringValue = String(value)
            }
            paramData.updateParamDetails()
            if paramData.aggravationType != "" {
                resultParamArr.append(paramData)
            }
        }
        self.resultParams = resultParamArr
    }
    
    func manageSection() {
        self.arr_section.removeAll()
        
        self.arr_section.append(["identifier": "kpv_res"])
        self.arr_section.append(["identifier": "detailed_res"])
        self.arr_section.append(["identifier": "bottom"])
        
        self.tblView.reloadData()
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.arr_section.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let str_identifier = self.arr_section[indexPath.row]["identifier"] as? String ?? ""
        if str_identifier == "kpv_res" {
            let cell = tableView.dequeueReusableCell(withClass: CurrentBalTableCell.self, for: indexPath)
            cell.selectionStyle = .none
            
            cell.lbl_kapha.text = self.str_K_presentage_Cloud
            cell.lbl_pitta.text = self.str_P_presentage_Cloud
            cell.lbl_vata.text = self.str_V_presentage_Cloud

            if (appDelegate.dic_patient_response?.cloud_vikriti ?? "") == CurrentKPVStatus.BALANCED.rawValue {
                cell.img_aggravation.image = UIImage.init(named: "icon_balanced")
                cell.lbl_aggravation.text = "Patient is Balanced"
            }
            else {
                cell.lbl_aggravation.text = "Patient \((appDelegate.dic_patient_response?.cloud_vikriti ?? "").uppercased()) is aggravated"

                if (appDelegate.dic_patient_response?.cloud_vikriti ?? "").uppercased() == CurrentKPVStatus.KAPHA.rawValue.uppercased() {
                    cell.img_aggravation.image = UIImage.init(named: "icon_kapha")
                }
                else if (appDelegate.dic_patient_response?.cloud_vikriti ?? "").uppercased() == CurrentKPVStatus.PITTA.rawValue.uppercased() {
                    cell.img_aggravation.image = UIImage.init(named: "icon_pitta")
                }
                else {
                    cell.img_aggravation.image = UIImage.init(named: "icon_vata")
                }
            }

            return cell
        }
        else if str_identifier == "detailed_res" {
            let cell = tableView.dequeueReusableCell(withClass: ParamsTableCell.self, for: indexPath)
            cell.delegate = self
            cell.selectionStyle = .none
            var getHeihjt:Double = Double(Double(self.resultParams.count) / 2.0).rounded(.up)
            getHeihjt = getHeihjt * 140
            cell.constraint_collect_viewHeight.constant = getHeihjt + 50
            cell.configureUI(resultParams: self.resultParams)
        
            return cell
        }else {
            let cell = tableView.dequeueReusableCell(withClass: MenualAssessmentTableCell.self, for: indexPath)
            cell.selectionStyle = .none
            cell.btn_yes.isHidden = true
            cell.btn_skip.isHidden = true

            if appDelegate.dic_patient_response?.assessment_mode == "naadi_assessment" {
                cell.btn_yes.isHidden = false
                cell.btn_skip.isHidden = false
                cell.lbl_skip.text = "Home"
                cell.lbl_yes.text = "Generate Report"
            }
            else {
                cell.btn_yes.isHidden = false
                cell.btn_skip.isHidden = true
                cell.lbl_yes.text = "Next"
            }
            
            cell.didTappedYesButton = { (sender) in
                if (appDelegate.dic_patient_response?.assessment_type_done ?? "") == "naadi_by_doctor_done" {
                    
                    if (appDelegate.dic_patient_response?.doctor_vikriti ?? "").lowercased() ==  (appDelegate.dic_patient_response?.cloud_vikriti ?? "").lowercased() {
                        self.callAPIforSubmitVikritiResponse(fromVC: self, go_to_screen: "naadi_question")
                    }
                    else {
                        self.open_AggravationPopup()
                    }
                }
                else {
                    self.callAPIforSubmitVikritiResponse(fromVC: self, go_to_screen: "naadi_question")
                }
            }
            
            cell.didTappedSkipButton = { (sender) in
                self.callAPIforSubmitVikritiResponse(fromVC: self, go_to_screen: "skip")
            }
            
            
            return cell
        }
        
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func open_AggravationPopup() {
        let objDialouge = SelectAggravationDialouge(nibName:"SelectAggravationDialouge", bundle:nil)
        objDialouge.delegate = self
        objDialouge.str_aggravation_doctor = appDelegate.dic_patient_response?.doctor_vikriti ?? ""
        objDialouge.str_aggravation_sanaay = appDelegate.dic_patient_response?.cloud_vikriti ?? ""
        self.addChild(objDialouge)
        objDialouge.view.frame = CGRect.init(x: 0, y: 0, width: screenWidth, height: screenHeight)
        self.view.addSubview((objDialouge.view)!)
        objDialouge.didMove(toParent: self)
    }
}

extension VikratiResultVC: SparshnaResultParamListCellDelegate {
    func showInfoOfParam(at index: Int) {
        let resultParam = self.resultParams[index]
        let vc = ResultParamDetailVC.instantiate(fromAppStoryboard: .Dashboard)
        vc.resultParam = resultParam
        vc.modalPresentationStyle = .overCurrentContext
        vc.modalTransitionStyle = .crossDissolve
        if let tabVC = self.tabBarController {
            tabVC.present(vc, animated: true, completion: nil)
        } else {
            self.present(vc, animated: true, completion: nil)
        }
    }
}

//MARK: - APi Call
extension VikratiResultVC {
    
    func callAPIforSubmitVikritiResponse(fromVC: UIViewController, go_to_screen: String, aggravation: String = "") {
        
        var str_vikriti = appDelegate.dic_patient_response?.cloud_vikriti ?? ""
        if aggravation != "" {
            str_vikriti = aggravation
        }
        
        if Connectivity.isConnectedToInternet {
            ShowProgressHud(message: AppMessage.plzWait)
            let urlString = BASE_URL + APIEndpoints.Ksubmit_vikratiResponse.rawValue
            let params = ["ffs": "",
                          "ppf": "",
                          "vikriti_type": "1",
                          "language_id": "1",
                          "vikriti": str_vikriti,
                          "patient_id": appDelegate.dic_patient_response?.patient_id ?? "",
                          "graph_params": appDelegate.dic_patient_response?.graph_params ?? "",
                          "oxymeter_vikriti": appDelegate.dic_patient_response?.cloud_vikriti ?? "",
                          "vikriti_percentage": appDelegate.dic_patient_response?.cloud_vikriti_prensentage ?? "",
                          "vikriti_sparshna_response": appDelegate.dic_patient_response?.last_assessment_data ?? "",
                          "row_ppg": appDelegate.dic_patient_response?.row_ppg ?? "",
                          "pi_index": appDelegate.dic_patient_response?.pi_index ?? 0.0,
                          "spo": appDelegate.dic_patient_response?.spo ?? 0,
                          "hr": appDelegate.dic_patient_response?.hr ?? 0] as [String : Any]
            
            Alamofire.request(urlString, method: .post, parameters: params, encoding:URLEncoding.default,headers: Utils.apiCallHeaders).responseJSON  { response in
                switch response.result {
                    
                case .success(let values):
                    print(response)
                    guard let dicResponse = (values as? Dictionary<String,AnyObject>) else {
                        DispatchQueue.main.async(execute: {
                            DismissProgressHud()
                        })
                        return
                    }
                    
                    if dicResponse["status"] as? String == "error" {
                        DispatchQueue.main.async(execute: {
                            DismissProgressHud()
                            Utils.showAlertOkController(title: "", message: (dicResponse["message"] as? String ?? ""), buttons: ["Ok"]) { success in
                                //fromVC.navigationController?.popViewController(animated: true)
                            }
                        })
                        return
                    }
                    
                    DispatchQueue.main.async(execute: {
                        DismissProgressHud()
                    })
                    let dic_response = dicResponse["data"] as? [String: Any] ?? [:]

                    if go_to_screen == "naadi_question" {
                        if appDelegate.dic_patient_response?.assessment_mode == "naadi_assessment" {
                            self.callAPIforGenerateReport()
                        }
                        else if appDelegate.dic_patient_response?.assessment_mode == "rapid_assessment" {
                            let obj = Story_Dashboard.instantiateViewController(withIdentifier: "SuggestionVC") as! SuggestionVC
                            self.navigationController?.pushViewController(obj, animated: true)
                        }
                        else if appDelegate.dic_patient_response?.assessment_mode == "complete_assessment" && appDelegate.dic_patient_response?.assessment_type == "naadi_by_sanaay" {
                            
                            if appDelegate.dic_patient_response?.assessment_type_done == nil || (appDelegate.dic_patient_response?.assessment_type_done ?? "") == "" {
                                self.openPopup_forAskCompleteAssessment()
                            }
                            else {
                                let obj = Story_Dashboard.instantiateViewController(withIdentifier: "SuggestionVC") as! SuggestionVC
                                self.navigationController?.pushViewController(obj, animated: true)
                            }
                        }
                        else {
                            self.openPopup_forAskCompleteAssessment()
                        }
                    }
                    else {
                        self.back_cklick()
                    }
                    
                    
                    
                case .failure(let error):
                    Utils.showAlertWithTitleInController("", message: error.localizedDescription, controller: fromVC)
                }
                DispatchQueue.main.async(execute: {
                    DismissProgressHud()
                })
            }
        }else {
            Utils.showAlert(withMessage: AppMessage.no_internet)
        }
    }
    
    func callAPIforGenerateReport() {
        self.view.endEditing(true)
        let strdoc_ass = "NA"
        let strlifestyle_sugg = "NA"
            
        var paraamss = [String: Any]()
        paraamss["yogasana"] = ""
        paraamss["meditation"] = ""
        paraamss["pranayam"] = ""
        paraamss["kriya"] = ""
        paraamss["mudra"] = ""
        paraamss["panchkarma_suggestions"] = ""
        paraamss["breakfast_food"] = ""
        paraamss["lunch_food"] = ""
        paraamss["dinner_food"] = ""
        paraamss["herbal_suggestions"] = ""
        paraamss["food_suggestions"] = ""
        paraamss["advice_investigations"] = ""
        paraamss["no_of_days"] = ""
        paraamss["days_selection"] = ""
        paraamss["language_id"] = "1"
        paraamss["patient_id"] = appDelegate.dic_patient_response?.patient_id ?? ""
        paraamss["health_complaints"] = appDelegate.dic_patient_response?.health_complaints ?? ""
        paraamss["doctor_assessment"] = strdoc_ass.trimed()
        paraamss["lifestyle_suggestions"] = strlifestyle_sugg.trimed()
        paraamss["date_time"] = ""
        paraamss["from_time"] = ""
        paraamss["to_time"] = ""

        if Connectivity.isConnectedToInternet {
            ShowProgressHud(message: AppMessage.plzWait)
            
            let urlString = BASE_URL + APIEndpoints.AddSuggetions_Report.rawValue
            ServiceCustom.shared.requestURL(urlString, Method: .post, parameters: paraamss) { responsee, isSuccess, errorrr, status in
                DismissProgressHud()
                debugPrint(responsee)
                if let isSuccess = responsee?["status"] as? String, isSuccess == "success" {
                    
                    guard let dataaa = responsee?["data"] as? [[String: Any]] else {
                        return
                    }
                    var strreporrtlink = dataaa[0]["report_link"] as? String ?? ""
                    debugPrint(dataaa[0]["report_link"] as? String ?? "")
                    //strreporrtlink = strreporrtlink.replacingOccurrences(of: "ViewResult", with: "ViewResultios")//Temp added
                    self.goToshowingreport(report_link: strreporrtlink)
                }
                
            }
        }
        else {
            DismissProgressHud()
            self.view.makeToast(AppMessage.no_internet)
        }
    }
    
    func goToshowingreport(report_link: String) {
        let arr_pdfname = report_link.components(separatedBy: "/")
        self.str_pdf_name = "sanaay_d_report_\(arr_pdfname.last ?? "1").pdf"
        
        ShowProgressHud(message: AppMessage.repoerLoading)
        self.webView_iPad.uiDelegate = self
        self.webView_iPad.navigationDelegate = self
        self.webView_iPad.accessibilityValue = report_link
        
        DispatchQueue.main.async {
            if let url = URL(string: report_link) {
                let request = URLRequest(url: url)
                self.webView_iPad.load(request)
            }
            else {
                DismissProgressHud()
            }
        }
    }
    
    //MARK: - WEB VIEW DELEGATE
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {

//        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 8.0) {
//            DismissProgressHud()
//            let vc = ReportVC.instantiate(fromAppStoryboard: .Assessment)
//            vc.screenFrom = .direct_back
//            vc.str_reportLink = self.webView_iPad.accessibilityValue ?? ""
//            self.navigationController?.pushViewController(vc, animated: true)
//        }
        
//        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
//            self.exportToPDF()
//        }
        
        // Keep checking until the page is fully loaded
        waitUntilJSRendered(in: webView) { [weak self] in
            guard let self = self else { return }
            print("📄 Page fully loaded, exporting PDF...")
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 6.0) {
                self.exportToPDF()
            }
        }
    }
    
    private func waitUntilJSRendered(in webView: WKWebView, completion: @escaping () -> Void) {
        let js = """
        (function() {
            if (document.readyState !== 'complete') {
                return false;
            }
            // Check if DOM size has stabilized (for JS-rendered content)
            var body = document.body;
            var html = document.documentElement;
            var height = Math.max(body.scrollHeight, body.offsetHeight,
                                  html.clientHeight, html.scrollHeight, html.offsetHeight);
            
            if (window.__lastHeight === height) {
                return true; // Height hasn't changed → assume rendering is done
            }
            window.__lastHeight = height;
            return false;
        })();
        """

        webView_iPad.evaluateJavaScript(js) { result, _ in
            if let isReady = result as? Bool, isReady {
                print("✅ JS rendering finished")
                completion()
            } else {
                // Retry after short delay
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    self.waitUntilJSRendered(in: webView, completion: completion)
                }
            }
        }
    }
    
    
    func exportToPDF() {
        let config = WKPDFConfiguration()
        
        self.webView_iPad.createPDF(configuration: config) { result in
            switch result {
            case .success(let data):
                // Save PDF in Documents
                let docPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
                let fileURL = docPath.appendingPathComponent(self.str_pdf_name)

                do {
                    
                    // ✅ Remove old file if exists
                    if FileManager.default.fileExists(atPath: fileURL.path) {
                        try FileManager.default.removeItem(at: fileURL)
                        print("🗑 Old PDF removed: \(fileURL)")
                    }
                    
                    
                    try data.write(to: fileURL)
                    print("✅ PDF Saved at: \(fileURL)")
                    self.moveReportScreen(pdf_fileURL: fileURL)
                    
                } catch {
                    print("❌ Failed to save PDF: \(error.localizedDescription)")
                    Utils.showAlertOkController(title: "", message: "Failed to load PDF", buttons: ["Ok"]) { success in
                    }
                }

            case .failure(let error):
                print("❌ Failed to create PDF: \(error.localizedDescription)")
                Utils.showAlertOkController(title: "", message: "Failed to load PDF", buttons: ["Ok"]) { success in
                }
            }
        }
    }
    
    func moveReportScreen(pdf_fileURL: URL? = nil) {
        DismissProgressHud()
        let vc = ReportVC.instantiate(fromAppStoryboard: .Assessment)
        vc.documentURL = pdf_fileURL
        vc.screenFrom = .direct_back
        vc.str_reportLink = pdf_fileURL?.absoluteString ?? ""
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func openPopup_forAskCompleteAssessment() {
        let objDialouge = AlertPopUpAction(nibName:"AlertPopUpAction", bundle:nil)
        objDialouge.delegate = self
        self.addChild(objDialouge)
        objDialouge.view.frame = CGRect.init(x: 0, y: 0, width: screenWidth, height: screenHeight)
        self.view.addSubview((objDialouge.view)!)
        objDialouge.didMove(toParent: self)
    }
    
    func aggravation_Action(_ isClicked: Bool, aggravation_type: String) {
        if (appDelegate.dic_patient_response?.assessment_type_done ?? "") == "naadi_by_doctor_done" {
            if (appDelegate.dic_patient_response?.assessment_type ?? "") == "naadi_by_sanaay" {
                self.callAPIforSubmitVikritiResponse(fromVC: self, go_to_screen: "naadi_question")
            }
        }
        else {
            if aggravation_type == "skip" {
                self.callAPIforGenerateReport()
                //self.back_cklick()
            }
            else {
                let obj = Story_Assessment.instantiateViewController(withIdentifier: "NaadiQuestionaireVC") as! NaadiQuestionaireVC
                self.navigationController?.pushViewController(obj, animated: true)
            }
        }
    }
}
