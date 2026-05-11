//
//  questionPostsViewController.swift
//  PeerlyV2
//
//  Created by Shayan Bhatti on 2024-07-20.
//

import UIKit
import Firebase
import FirebaseCore
import FirebaseFirestore
import FirebaseAuth
import FirebaseStorage
import SwiftKeychainWrapper
import Swift

class questionPostsViewController: UIViewController {
    var currentUserImgURL: String!
    var userUsername: String!
    @IBOutlet weak var postText: UITextView!
    @IBOutlet weak var userImage: circleView!
    @IBOutlet weak var usernameLabel: UILabel!
    var userPostIDs = [String]()
    var currentCourseTargert: String = ""
    
    @IBOutlet weak var textView: UITextView!
    var coursesList = [String]()
    
    @IBOutlet weak var coursesPopUpButton: UIButton!
    override func viewDidLoad() {
        super.viewDidLoad()
        getUserData()
        textView.layer.cornerRadius = 20
        textView.layer.masksToBounds = true
        
        let titleLabel = UILabel()
                titleLabel.text = "Have A Question?"
                titleLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold) // Adjust the font size and weight
                titleLabel.sizeToFit() // Adjust the label size to fit the text
       
                
                // Set the custom label as the title view
                navigationItem.titleView = titleLabel
        navigationController?.navigationBar.tintColor = UIColor.black
        let backButton = UIBarButtonItem()
            backButton.title = " "
            navigationController?.navigationBar.backItem?.backBarButtonItem = backButton
        

        // Do any additional setup after loading the view.
    }
    func getUserData(){
        let userUid = KeychainWrapper.standard.string(forKey: "KEY_UID")
        
        Database.database().reference().child("users").child(userUid!).observe(DataEventType.value, with: { snapshot in
            if let postDict = snapshot.value as? [String : AnyObject] {
                self.currentUserImgURL = (postDict["userProfilePicture"] as! String)
                self.userUsername = (postDict["username"] as! String)
                self.uploadUserData(self.currentUserImgURL, self.userUsername)
            }
        })
        
        Database.database().reference().child("users").child(userUid!).child("courses").observeSingleEvent(of: .value) { snapshot in
            guard let coursesDict = snapshot.value as? [String: Any],
                  let coursesArray = coursesDict["courses"] as? [String] else {
                return
            }
            
            self.coursesList = coursesArray
            self.setPopupButton(self.coursesList)
        }
        
    }
        func uploadUserData(_ userImageUrl: String, _ userUsernameText: String){
            let httpsReference = Storage.storage().reference(forURL: userImageUrl)
            
            httpsReference.getData(maxSize: 1 * 1024 * 1024) { data, error in
                if let error = error {
                    // Uh-oh, an error occurred!
                } else {
                    // Data for "images/island.jpg" is returned
                    let image = UIImage(data: data!)
                    self.userImage.image = image
                    self.usernameLabel.text = userUsernameText
                }
            }
        }
        /*let httpsReference = Storage.storage().reference(forURL: self.currentUserImgURL)
        
        httpsReference.getData(maxSize: 1 * 1024 * 1024) { data, error in
          if let error = error {
            // Uh-oh, an error occurred!
          } else {
            // Data for "images/island.jpg" is returned
            let image = UIImage(data: data!)
            self.userImage.image = image
              self.usernameLabel.text = self.userUsername
          }
        }*/
        
    
    override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            textView.becomeFirstResponder()
        }
    func setPopupButton(_ coursesList: [String]){
        var menuItems = [UIAction]()
                let optionClosure = { (action: UIAction) in
                    self.coursesPopUpButton.setTitle(action.title, for: .normal)
                    self.currentCourseTargert = action.title
                }
                
        for course in coursesList{
            switch course{
            case "Math":
                menuItems.append(UIAction(title: "Math", state: .off, handler: optionClosure))
            case "English":
                menuItems.append(UIAction(title: "English", state: .off, handler: optionClosure))
            case "Physics":
                menuItems.append(UIAction(title: "Physics", state: .off, handler: optionClosure))
            case "Chemistry":
                menuItems.append(UIAction(title: "Chemistry", state: .off, handler: optionClosure))
            case "Biology":
                menuItems.append(UIAction(title: "Biology", state: .off, handler: optionClosure))
            case "Computer Science":
                menuItems.append(UIAction(title: "Computer Science", state: .off, handler: optionClosure))
            case "Business":
                menuItems.append(UIAction(title: "Business", state: .off, handler: optionClosure))
            case "Arts":
                menuItems.append(UIAction(title: "Arts", state: .off, handler: optionClosure))
            case "French":
                menuItems.append(UIAction(title: "French", state: .off, handler: optionClosure))
            case "Social Sciences":
                menuItems.append(UIAction(title: "Social Sciences", state: .off, handler: optionClosure))
            default:
                menuItems.append(UIAction(title: "C or W Studies", state: .off, handler: optionClosure))
            }
        }
                
                // Set up the UIMenu with the menu items
                let menu = UIMenu(title: "", children: menuItems)
                
                // Assign the menu to the button
        coursesPopUpButton.menu = menu
        coursesPopUpButton.showsMenuAsPrimaryAction = true
        coursesPopUpButton.changesSelectionAsPrimaryAction = false
                
                // Set the initial title to prompt the user
        coursesPopUpButton.setTitle("Set Courses", for: .normal)
        
        
        }
    
    @objc func signOut (_ sender: AnyObject) {
           KeychainWrapper.standard.removeObject(forKey: "uid")
           do {
               try Auth.auth().signOut()
           } catch let signOutError as NSError {
               print ("Error signing out: %@", signOutError)
           }
           dismiss(animated: true, completion: nil)
       }
    
    
    
    
    @IBAction func post(_ sender: AnyObject) {
            let courseTarget = self.currentCourseTargert
        if courseTarget == ""{return}
            let userID = Auth.auth().currentUser?.uid
            Database.database().reference().child("users").child(userID!).observeSingleEvent(of: .value, with: { (snapshot) in
                
                let data = snapshot.value as! Dictionary<String, AnyObject>
                let username = data["username"]
                let userProfilePicture = data["userProfilePicture"]
                let grade = data["grade"]
                
                let post: Dictionary<String, AnyObject> = [
                    "username": username as AnyObject,
                    "userProfilePicture": userProfilePicture as AnyObject,
                    "postText": self.postText.text as AnyObject,
                    "courseTarget": courseTarget as AnyObject,
                    "answersNum": 0 as AnyObject,
                    "grade": grade as AnyObject
                ]
                
                let postKeyID = Database.database().reference().child("textPosts").childByAutoId().key
                let firebasePost = Database.database().reference().child("textPosts").child(postKeyID!)
                firebasePost.setValue(post)
                
                let targettedFirebasePost = Database.database().reference().child("specificTextPosts").child(courseTarget).child(postKeyID!)
                targettedFirebasePost.setValue(post)
                
                
                self.userPostIds(postKeyID!)
                
                
                
                
            }) { (error) in
                print(error.localizedDescription)
            }
        
        
        navigationController?.popViewController(animated: true)
        }
    func userPostIds(_ postId: String){
        
        var updatedPostIds = [String]()
        var previousAnswerNums = [String]()
        
        let userUid = KeychainWrapper.standard.string(forKey: "KEY_UID")
        
        Database.database().reference().child("users").child(userUid!).child("postIDs").observeSingleEvent(of: .value) { (snapshot)  in
            
            if let postIdsDict = snapshot.value as? [String: Any],
                       let postIdsArray = postIdsDict["postIDs"] as? [String] {
                        updatedPostIds = postIdsArray
                updatedPostIds.append(postId)
                Database.database().reference().child("users").child(userUid!).child("postIDs").setValue(["postIDs": updatedPostIds]  as [String : Any])
            }else{
                updatedPostIds.append(postId)
                Database.database().reference().child("users").child(userUid!).child("postIDs").setValue(["postIDs": updatedPostIds]  as [String : Any])
            }
        
        }
        getAnswersListSet()
        
        
        
    }
    
    func getAnswersListSet(){
        let userUid = KeychainWrapper.standard.string(forKey: "KEY_UID")
        var previousAnswerNums = [String]()
        Database.database().reference().child("users").child(userUid!).child("answerNumsList").observeSingleEvent(of: .value) { (snapshot)  in
            
            if let answerNumsDict = snapshot.value as? [String: Any],
                       let answersNumArray = answerNumsDict["answerNumsList"] as? [String] {
                previousAnswerNums = answersNumArray
                previousAnswerNums.append("0")
                Database.database().reference().child("users").child(userUid!).child("answerNumsList").setValue(["answerNumsList": previousAnswerNums]  as [String : Any])
            }else{
                previousAnswerNums.append("0")
                Database.database().reference().child("users").child(userUid!).child("answerNumsList").setValue(["answerNumsList": previousAnswerNums]  as [String : Any])
            }
        
        }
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


