//
//  PatientHistoryVC.swift
//  SaNaay
//
//  Created by DEEPAK JAIN on 22/07/24.
//

import UIKit
import Alamofire
import SafariServices
import WebKit

class PatientHistoryVC: UIViewController, WKNavigationDelegate, SFSafariViewControllerDelegate, WKUIDelegate, delegate_selection_Action {
    
    var arr_Data = [PatientListDataResponse?]()
    @IBOutlet weak var tbl_view: UITableView!
    @IBOutlet weak var view_SearchBG: UIView!
    @IBOutlet weak var txt_SearchBar: UISearchBar!
    @IBOutlet weak var view_NoDataBG: UIView!
    @IBOutlet weak var btn_EditPatient: UIButton!
    @IBOutlet weak var btn_EditPrakriti: UIControl!
    @IBOutlet weak var constraint_view_Search_HEIGHT: NSLayoutConstraint!
    
    @IBOutlet weak var webView_iPad: WKWebView!
    private let viewModel: RegisterViewModel = RegisterViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view_NoDataBG.isHidden = true
        ARBleManager.shareInstance.isBluetoothPermissionGiven(fromVC: self)
        
        
        //Register Table Cell
        self.tbl_view.register(nibWithCellClass: patientlistTableCell.self)
        
        self.callAPIforPatientHistoryList()
    }
    
    /*
     // MARK: - Navigation
     
     // In a storyboard-based application, you will often want to do a little preparation before navigation
     override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
     // Get the new view controller using segue.destination.
     // Pass the selected object to the new view controller.
     }
     */
    
    // MARK: - UIButton Action
    @IBAction func btn_Back_Action(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btn_bookAppointment_Action(_ sender: UIButton) {
        let vc = ScheduleAppoinmentVC.instantiate(fromAppStoryboard: .Dashboard)
        vc.dic_response = appDelegate.dic_patient_response
        vc.screenForm = .bookappointment
        vc.from_patientHistory = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btn_retest_Now_Action(_ sender: UIButton) {
        self.openPopup()
        
//        let vc = AddHealthComplainVC.instantiate(fromAppStoryboard: .Dashboard)
//        vc.screenFrom = .retest_now
//        vc.str_patientID = self.pateitnID
//        vc.dic_response = appDelegate.dic_patient_response
//        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btn_Edit_Patient_Action(_ sender: UIButton) {
        let obj = Story_Dashboard.instantiateViewController(withIdentifier: "AddPatientVC") as! AddPatientVC
        obj.screenFrom = ScreenType.edit_patient
        self.navigationController?.pushViewController(obj, animated: true)
    }
    
    @IBAction func btn_Edit_Prakriti_Action(_ sender: UIButton) {
        if self.arr_Data.count != 0 {
            let obj = EditPrakritiVC.instantiate(fromAppStoryboard: .Assessment)
            obj.is_EditPrakriti = true
            obj.str_EditPrakriti_ID = self.arr_Data[0]?.id ?? ""
            self.navigationController?.pushViewController(obj, animated: true)
        }
    }
    
    
    func doneClicked_Action(_ isClicked: Bool, fromScreen: ScreenType, str_type: String) {
        
    }
    
    func openPopup() {
        let objDialouge = ChooseOptionDialouge(nibName:"ChooseOptionDialouge", bundle:nil)
        objDialouge.delegate = self
        self.addChild(objDialouge)
        objDialouge.view.frame = CGRect.init(x: 0, y: 0, width: screenWidth, height: screenHeight)
        self.view.addSubview((objDialouge.view)!)
        objDialouge.didMove(toParent: self)
    }
    
    func aggravation_Action(_ isClicked: Bool, aggravation_type: String) {
        if isClicked {
            if aggravation_type == "naadi_assessment" {
                self.callAPIforPatientDignosis()
            }
            else {
                let vc = AddHealthComplainVC.instantiate(fromAppStoryboard: .Dashboard)
                vc.screenFrom = .retest_now
                vc.dic_response = appDelegate.dic_patient_response
                self.navigationController?.pushViewController(vc, animated: true)
            }
        }
    }
    
}

    //MARK: - API CALL
extension PatientHistoryVC {
    
    func showToastMsg(_ appointment: Bool = false) {
        if appointment {
            self.view.makeToast("Appointment added successfully")
        }
        else {
            self.view.makeToast("Prakriti changes successfully")
        }
    }
    
    func callAPIforPatientHistoryList() {
        if Connectivity.isConnectedToInternet {
            ShowProgressHud(message: AppMessage.plzWait)
            
            let params = ["user_id": appDelegate.dic_patient_response?.user_id ?? ""]
            
            self.viewModel.getPatientList_API(body: params, endpoint: APIEndpoints.patient_history) { status, result, error in
                switch status {
                case .loading:
                    break
                case .success:
                    DismissProgressHud()
                    if result?.status == "success" {
                        guard let dataaa = result?.data else {
                            return
                        }
                        debugPrint(dataaa)
                        self.arr_Data = dataaa
                        self.view_NoDataBG.isHidden = self.arr_Data.count == 0 ? false : true
                        self.tbl_view.reloadData()
                        
                    }
                    else {
                        guard let msgg = result?.message else {
                            return
                        }
                        self.view.makeToast(msgg)
                    }
                    break
                case .error:
                    DismissProgressHud()
                    break
                }
            }
        }else {
            DismissProgressHud()
            self.view.makeToast(AppMessage.no_internet)
        }
    }
    
    
    func callAPIforPatientDignosis() {
        if Connectivity.isConnectedToInternet {
            ShowProgressHud(message: AppMessage.plzWait)

            let urlString = BASE_URL +  APIEndpoints.PatientDiagnosis.rawValue

            let param = ["patient_id": "",
                         "daily_routine": "",
                         "family_history": "",
                         "personal_history": "",
                         "health_complaints": "",
                         "patient_investigation": "",
                         "user_id": appDelegate.dic_patient_response?.user_id ?? ""] as [String : Any]
            
            Alamofire.request(urlString, method: .post, parameters: param, encoding:URLEncoding.default, headers: Utils.apiCallHeaders).validate().responseJSON(queue: DispatchQueue.main, options: JSONSerialization.ReadingOptions.allowFragments)  { [weak self] response in
                guard let `self` = self else {
                    return
                }
                switch response.result {
                case .success(let value):
                    print(response)
                    guard let dicResponse = (value as? [String: Any]) else {
                        DispatchQueue.main.async(execute: {
                            DismissProgressHud()
                        })
                        return
                    }

                    if dicResponse["status"] as? String == "error" {
                        DispatchQueue.main.async(execute: {
                            DismissProgressHud()
                            Utils.showAlert(withMessage: dicResponse["message"] as? String ?? "Something went wrong, please try again")
                        })
                        return
                    }

                    let dic_result = dicResponse["data"] as? [String: Any] ?? [:]
                    var strPatientID = dic_result["patient_id"] as? String ?? ""
                    if strPatientID == "" {
                        strPatientID = "\(dic_result["patient_id"] as? Int ?? 0)"
                    }
                    appDelegate.dic_patient_response?.patient_id = strPatientID
                    
                    appDelegate.dic_patient_response?.assessment_mode = "naadi_assessment"
                    
                    let vc = SelectVikritiTest.instantiate(fromAppStoryboard: .Assessment)
                    vc.is_showingSaNaaYOnly = true
                    self.navigationController?.pushViewController(vc, animated: true)
                    
                    DispatchQueue.main.async(execute: {
                        DismissProgressHud()
                    })
                    
                case .failure(let error):
                    print(error)
                    Utils.showAlertOkController(title: "", message: error.localizedDescription, buttons: ["Ok"]) { success in
                    }
                }
                DispatchQueue.main.async(execute: {
                    DismissProgressHud()
                })
            }
        } else {
            Utils.showAlertOkController(title: "", message: AppMessage.no_internet, buttons: ["Ok"]) { success in
            }
        }
    }
}

    //MARK: - UITableView Delegste Datasourcr Method
extension PatientHistoryVC: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.arr_Data.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "patientlistTableCell", for: indexPath) as! patientlistTableCell
        cell.selectionStyle = .none
        cell.btn_delete.isHidden = true
        
        let dic_detail = self.arr_Data[indexPath.row]
        cell.lbl_Name.text = dic_detail?.patient_name ?? ""
        cell.lbl_Aggravation.font = UIFont.AppFontMedium(15)
        cell.lbl_Aggravation.text = (dic_detail?.vikriti ?? "-") == "" ? "Test not done" : dic_detail?.vikriti ?? "Test not done"
        cell.lbl_LastVisited.text = "Last visited at \(dic_detail?.visit_time ?? "")"
        
        let straggravition = dic_detail?.vikriti ?? ""
        
        if straggravition.lowercased() == "pitta" {
            cell.constraint_img_Height.constant = 20
            cell.img_Aggravation.image = UIImage.init(named: "icon_pitta")
            cell.view_Aggravation_BG.backgroundColor = UIColor.init(hex: "FFEEC3")
        }
        else if straggravition.lowercased() == "vata" {
            cell.constraint_img_Height.constant = 20
            cell.img_Aggravation.image = UIImage.init(named: "icon_vata")
            cell.view_Aggravation_BG.backgroundColor = UIColor.init(hex: "D0DFFF")
        }
        else {
            cell.img_Aggravation.image = UIImage.init(named: "icon_kapha")
            cell.view_Aggravation_BG.backgroundColor = (dic_detail?.vikriti ?? "-") == "" ? UIColor.clear : UIColor.init(hex: "E8FFB4")
            
            if straggravition == "" {
                cell.img_Aggravation.image = nil
                cell.constraint_img_Height.constant = 0
                cell.view_Aggravation_BG.backgroundColor = .clear
                cell.lbl_Aggravation.font = UIFont.AppFontRegular(14)
            }
            else {
                cell.constraint_img_Height.constant = 20
            }
        }
        
        
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let str_Vikriti = self.arr_Data[indexPath.row]?.vikriti ?? "-"
        var str_report = self.arr_Data[indexPath.row]?.report_link ?? ""
        str_report = str_report.replacingOccurrences(of: "ViewResult", with: "ViewResultios")//Temp added
        if str_Vikriti != "" {
            
            if str_report != "" {
                ShowProgressHud(message: AppMessage.plzWait)
                self.webView_iPad.uiDelegate = self
                self.webView_iPad.navigationDelegate = self
                self.webView_iPad.accessibilityValue = str_report
                if let url = URL(string: str_report) {
                    let request = URLRequest(url: url)
                    self.webView_iPad.load(request)
                }
                else {
                    DismissProgressHud()
                }
                
            }
            else {
                self.view.makeToast("Something went wrong please retest again")
            }
        }
    }
    
    //MARK: - WEB VIEW DELEGATE
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {

        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 8.0) {
            DismissProgressHud()
            
            let vc = ReportVC.instantiate(fromAppStoryboard: .Assessment)
            vc.str_reportLink = self.webView_iPad.accessibilityValue ?? ""
            self.navigationController?.pushViewController(vc, animated: true)
        }
        
    }
    
    func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
        controller.dismiss(animated: true, completion: nil)
    }

    
    func AlertDeletePatient(patient_id: String) {
        let alert = UIAlertController.init(title: "Delete Patient", message: "", preferredStyle: UIAlertController.Style.alert)
        
        let attributedMessage = NSMutableAttributedString(string: "\nAre you sure, you want to delete this patient?", attributes: [NSAttributedString.Key.font: UIFont.AppFontMedium(16)])
        alert.setValue(attributedMessage, forKey: "attributedMessage")
        
        let actionCancel = UIAlertAction.init(title: "No", style: UIAlertAction.Style.cancel, handler: { (action) in
            self.dismiss(animated: true)
        })
        
        let actionOK = UIAlertAction.init(title: "Yes", style: UIAlertAction.Style.destructive, handler: { (action) in
            self.callAPIforDeletePatient(patientid: patient_id)
        })
        
        alert.addAction(actionOK)
        alert.addAction(actionCancel)
        self.present(alert, animated: true, completion: nil)
        for textfield: UIView in (alert.textFields ?? [])! {
            let container: UIView = textfield.superview!
            let effectView: UIView = container.superview!.subviews[0]
            container.backgroundColor = UIColor.clear
            effectView.removeFromSuperview()
        }
    }
    
    func callAPIforDeletePatient(patientid: String) {
        if Connectivity.isConnectedToInternet {
            ShowProgressHud(message: AppMessage.plzWait)
            
            let urlString = BASE_URL +  APIEndpoints.DeletePatientInfo.rawValue
            
            let param = ["patient_id": patientid] as [String : Any]
            
            
            Alamofire.request(urlString, method: .post, parameters: param, encoding:URLEncoding.default, headers: Utils.apiCallHeaders).validate().responseJSON(queue: DispatchQueue.main, options: JSONSerialization.ReadingOptions.allowFragments)  { [weak self] response in
                guard let `self` = self else {
                    return
                }
                switch response.result {
                case .success(let value):
                    print(response)
                    guard let dicResponse = (value as? [String: Any]) else {
                        DispatchQueue.main.async(execute: {
                            DismissProgressHud()
                        })
                        return
                    }
                    
                    if dicResponse["status"] as? String == "error" {
                        DispatchQueue.main.async(execute: {
                            DismissProgressHud()
                            Utils.showAlert(withMessage: dicResponse["message"] as? String ?? "Something went wrong, please try again")
                        })
                        return
                    }
                    
                    let str_status = dicResponse["status"] as? String ?? ""
                    if str_status == "success" {
                        if let indx = self.arr_Data.firstIndex(where: { dic_patient in
                            return (dic_patient?.patient_id ?? "") == patientid
                        }) {
                            self.arr_Data.remove(at: indx)
                        }
                        self.tbl_view.reloadData()
                        
                    }
                    
                    DispatchQueue.main.async(execute: {
                        DismissProgressHud()
                    })
                    
                case .failure(let error):
                    print(error)
                    Utils.showAlertOkController(title: "", message: error.localizedDescription, buttons: ["Ok"]) { success in
                    }
                }
                DispatchQueue.main.async(execute: {
                    DismissProgressHud()
                })
            }
        } else {
            Utils.showAlertOkController(title: "", message: AppMessage.no_internet, buttons: ["Ok"]) { success in
            }
        }
    }
}


