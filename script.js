// Smooth scrolling for navigation links
document.querySelectorAll('a[href^="#"]').forEach(anchor => {
    anchor.addEventListener('click', function (e) {
        e.preventDefault();
        const target = document.querySelector(this.getAttribute('href'));
        if (target) {
            target.scrollIntoView({
                behavior: 'smooth',
                block: 'start'
            });
        }
    });
});

// CTA Button scroll to blog
document.querySelector('.cta-btn').addEventListener('click', function () {
    document.getElementById('blog').scrollIntoView({
        behavior: 'smooth',
        block: 'start'
    });
});

// Contact form handling
document.getElementById('contactForm').addEventListener('submit', function (e) {
    e.preventDefault();
    
    const name = document.getElementById('name').value;
    const email = document.getElementById('email').value;
    const message = document.getElementById('message').value;
    
    if (name && email && message) {
        alert(`Thank you ${name}! Your message has been received. We'll get back to you at ${email} soon.`);
        this.reset();
    }
});

// Add active state to navigation links on scroll
window.addEventListener('scroll', () => {
    const sections = document.querySelectorAll('section');
    const navLinks = document.querySelectorAll('.nav-links a');
    
    let current = '';
    sections.forEach(section => {
        const sectionTop = section.offsetTop;
        if (scrollY >= sectionTop - 250) {
            current = section.getAttribute('id');
        }
    });
    
    navLinks.forEach(link => {
        link.classList.remove('active');
        if (link.getAttribute('href').slice(1) === current) {
            link.classList.add('active');
        }
    });
});

// Add read more functionality to blog cards
document.querySelectorAll('.read-more').forEach(link => {
    link.addEventListener('click', function (e) {
        e.preventDefault();
        alert('Full article view coming soon!');
    });
});

// Lazy loading placeholder for blog cards
document.querySelectorAll('.blog-card').forEach((card, index) => {
    card.style.animationDelay = `${index * 0.1}s`;
});

// Add animation class on page load
window.addEventListener('load', () => {
    document.body.classList.add('loaded');
});
