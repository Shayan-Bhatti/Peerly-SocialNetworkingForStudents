//
//  newUserSignUpViewController.swift
//  PeerlyV2
//
//  Created by Shayan Bhatti on 2024-07-14.
//

//Overview of File: This file is connected to the sign up page, it takes lots of information from the user such as name, birthday, grade. It also asks the user to type their email and make a password to register in the peerly google firebase server. Once user signs up, they are taken to the peerly app post feed. Additionaly, their email is now registerd on the server and they can login again in the future to keep their progress on the app.

//imported nessesary libraries
import UIKit
import Firebase
import FirebaseCore
import FirebaseFirestore
import FirebaseAuth
import FirebaseStorage
import SwiftKeychainWrapper
import Swift

class newUserSignUpViewController: UIViewController, UIImagePickerControllerDelegate & UINavigationControllerDelegate{
    
    
    
    var imagePicker : UIImagePickerController! //variable repersents the image picker controler that should appear on the UI when a user wants to select a photo to upload as their profile picture
    var selectedImage: UIImage!//variable repersents the selected profile image
    
    // elements from the main storyboard are repersented by variables
    @IBOutlet weak var errorTextLabel: UILabel!
    @IBOutlet weak var signupEmailField: UITextField!
    @IBOutlet weak var signupPasswordField: UITextField!
    @IBOutlet weak var signupProfilePictureField: UIImageView!
    @IBOutlet weak var signupDisplayNameField: UITextField!
    @IBOutlet weak var signUpGrade: UITextField!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        //image picker variable stores an instance of the UI image picker controller class
        imagePicker = UIImagePickerController()
        //editing is enabled on the image picker
        imagePicker.allowsEditing = true
        //current class will handle the delegate methods for the UIImagePickerController.
        imagePicker.delegate = self
        //the change profile picture button is initially hidden
        changeProfilePicButton.isHidden = true
    }
    
    
    //The storing user data function accepts a user ID(string) and stores all relevent user data (inside the userDataToStore variable) , such as the username, to the peerly google firebase database. Some data such as the profile image is also sotred in the google firebase storage. The Information stored (which is taken from the user) helps contribute to making an accurate profile for the user.
    func storingUserData(_ userId: String){
        //checks to see if the user has image data from whether they selected a profile picture
        if let imageData = self.signupProfilePictureField.image!.jpegData(compressionQuality: 0.2){
            // declares imgUid as a constant with a unique id
            let imgUid = NSUUID().uuidString
            //declares metaData as a constant which stores an instance of the StorageMetadata class which is a class provided by google firebase to hold metadata for a file stored in Firebase Storage
            let metaData = StorageMetadata()
            metaData.contentType = "image/jpeg"
            /*using the putData:metadata:completion: method to upload a file to Cloud Storage on google firebase. The method is found on the google firebase documentation: https://firebase.google.com/docs/storage/ios/upload-files?_gl=1*1476oe3*_up*MQ..*_ga*MTUxODE0NDQzNS4xNzIxMTc2NDU1*_ga_CW55HF8NVT*MTcyMTE3NjQ1NC4xLjAuMTcyMTE3NjQ1NC4wLjAuMA..*/
            let storageRef = Storage.storage().reference().child(imgUid)
                    storageRef.putData(imageData, metadata: metaData) { (metadata, error) in
                        if let error = error {
                            print("Error uploading image: \(error.localizedDescription)")
                            return
                        }
                //download URL is stored in the downloadURL constant which is used later to refer to the image contents
                        storageRef.downloadURL { (url, error) in
                                        if let error = error {
                                            print("Error getting download URL: \(error.localizedDescription)")
                                            return
                                        }
                    //constant holds user data that needs to be stored
                            if let downloadURL = url?.absoluteString {
                                Database.database().reference().child("users").child(userId).setValue(["username": self.signupDisplayNameField.text!, "userProfilePicture": downloadURL, "grade": self.signUpGrade.text!
                                                                                                      ]as [String : Any])}
                    
                    //the relevent user data is writen into the firebase database with respect to the specific user id
                    
                }
            }
        }
    }
    
    
    //function is triggered when button signup button is pressed. The function ensrues that all relevent text field are filled. if not gives an error. If the nessary information is provided, a new user is created and stored on the google firebase server
    @IBAction func signupButtonIsPressed(_ sender: Any) {
        // text from the main storyboard text fields are repersented by variables
        let displayName = signupDisplayNameField.text
        let signUpEmail = signupEmailField.text
        let signUpPassword = signupPasswordField.text
        //checks if the relevent informaton is filled in and the profile picture is selected
        if signUpEmail != "" && signUpPassword != "" && displayName != "" && self.signupProfilePictureField.image != nil{
            /*method creates a new user using the sign up email and password, registering the user on the firebase server. Method found in the firebase documentaion:https://firebase.google.com/docs/auth/ios/password-auth?_gl=1*w45o9u*_up*MQ..*_ga*MTM4MjI3MTM3LjE3MjExODkyMTk.*_ga_CW55HF8NVT*MTcyMTE4OTIxOS4xLjAuMTcyMTE4OTIxOS4wLjAuMA..*/
            Auth.auth().createUser(withEmail: signUpEmail ?? "no value", password: signUpPassword ?? "no value") { (user, error) in
                /*Database.database().reference(fromURL: "https://peerlyv2-default-rtdb.firebaseio.com/").child("users").child((user?.user.uid)!).setValue("testiing")*/
                self.storingUserData((user?.user.uid)!)//calls the storing user data function detailed above
                //stores user id in the device so that user does not need to login again when they open app again
                KeychainWrapper.standard.set((user?.user.uid)!, forKey: "KEY_UID")
                self.performSegue(withIdentifier: "toCourseSelector", sender: nil)//transitions to the app post feed screen
            }
        }else{//if relevent info is not filled
            //error messge is displayed onto the screen
            errorTextLabel.text = "*Please fill in all required fields*"
        }
    }
    // elements from the main storyboard are repersented by variables
    @IBOutlet weak var changeProfilePicButton: UIButton!
    @IBOutlet weak var profilePicButton: UIButton!
    //function is triggerd when change profile pic button is pressed and brings the image picker onto the screen
    @IBAction func changeProfilePicButtonPressed(_ sender: Any) {
        present(imagePicker, animated: true, completion: nil)
    }
    //function is triggerd when set profile pic button is pressed and brings the image picker onto the screen
    @IBAction func getPhotoButtonPressed(_ sender: Any) {
        present(imagePicker, animated: true, completion: nil)
        
    }
    
    //function is called when the user has selected an image using the image picker. It proceeds by displaying the profile image and changing the image buttons on the UI
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        //checks to see if the edited image exists and can be cast to a UIImage
        if let image = info[UIImagePickerController.InfoKey.editedImage] as? UIImage{
            //sets the image to the profile picture image view on sign up page
            signupProfilePictureField.image = image
            profilePicButton.isHidden = true //profile picture button is hidden
            changeProfilePicButton.isHidden = false//change profile picture button is visible
        }
        //dimiss image picker
        imagePicker.dismiss(animated: true, completion: nil)
    }
    
}


